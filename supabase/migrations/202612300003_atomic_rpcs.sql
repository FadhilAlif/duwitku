-- =============================================================================
-- Duwitku Migration 0003: 5 PostgreSQL RPC Atomik (BR-02 s/d BR-05)
-- Tanggal: 2026-12-30
--
-- PENTING — KOMPATIBILITAS duwitku-bot:
-- - SENGAJA TIDAK memasang DB TRIGGER otomatis pada tabel transactions!
-- - Hasil audit FadhilAlif/duwitku-bot (index.js:447-491) memastikan bot
--   masih meng-update wallets.initial_balance secara manual saat insert.
-- - Memasang trigger sekarang akan menyebabkan DOUBLE-DEDUCT / DOUBLE-CREDIT.
-- - Seluruh mutasi dari aplikasi Flutter v4 menggunakan 5 RPC atomik di bawah.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. create_transaction_atomic
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_transaction_atomic(
    p_category_id        BIGINT,
    p_wallet_id          UUID,
    p_amount             NUMERIC,
    p_transaction_date   TIMESTAMPTZ,
    p_type               TEXT,
    p_description        TEXT DEFAULT NULL,
    p_source_type        TEXT DEFAULT 'app',
    p_receipt_image_url  TEXT DEFAULT NULL,
    p_id                 UUID DEFAULT NULL
)
RETURNS public.transactions
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
    v_user_id    UUID := auth.uid();
    v_is_active  BOOLEAN;
    v_cat_type   TEXT;
    v_delta      NUMERIC;
    v_result     public.transactions;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna tidak terautentikasi';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Nominal transaksi harus lebih dari 0';
    END IF;

    IF p_type NOT IN ('income', 'expense') THEN
        RAISE EXCEPTION 'Tipe transaksi tidak valid: %', p_type;
    END IF;

    IF p_transaction_date IS NULL THEN
        RAISE EXCEPTION 'Tanggal transaksi wajib diisi';
    END IF;

    -- Lock wallet & validasi kepemilikan + status aktif
    SELECT w.is_active
    INTO v_is_active
    FROM public.wallets w
    WHERE w.id = p_wallet_id
      AND w.user_id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Dompet tidak ditemukan';
    END IF;

    IF NOT v_is_active THEN
        RAISE EXCEPTION 'Dompet yang dipilih sedang nonaktif';
    END IF;

    -- Validasi kategori milik user atau kategori bawaan + kesesuaian tipe
    SELECT c.type
    INTO v_cat_type
    FROM public.categories c
    WHERE c.id = p_category_id
      AND (c.user_id = v_user_id OR (c.is_default = TRUE AND c.user_id IS NULL));

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kategori tidak ditemukan';
    END IF;

    IF v_cat_type <> p_type THEN
        RAISE EXCEPTION 'Kategori tidak sesuai dengan tipe transaksi';
    END IF;

    v_delta := CASE WHEN p_type = 'income' THEN p_amount ELSE -p_amount END;

    UPDATE public.wallets
    SET initial_balance = initial_balance + v_delta
    WHERE id = p_wallet_id
      AND user_id = v_user_id;

    INSERT INTO public.transactions (
        id,
        user_id,
        category_id,
        wallet_id,
        amount,
        transaction_date,
        type,
        description,
        source_type,
        receipt_image_url
    )
    VALUES (
        COALESCE(p_id, gen_random_uuid()),
        v_user_id,
        p_category_id,
        p_wallet_id,
        p_amount,
        p_transaction_date,
        p_type,
        NULLIF(BTRIM(p_description), ''),
        COALESCE(NULLIF(BTRIM(p_source_type), ''), 'app'),
        NULLIF(BTRIM(p_receipt_image_url), '')
    )
    RETURNING * INTO v_result;

    RETURN v_result;
END;
$$;

-- -----------------------------------------------------------------------------
-- 2. update_transaction_atomic (Deadlock-free wallet locking)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.update_transaction_atomic(
    p_id                 UUID,
    p_category_id        BIGINT,
    p_wallet_id          UUID,
    p_amount             NUMERIC,
    p_transaction_date   TIMESTAMPTZ,
    p_type               TEXT,
    p_description        TEXT DEFAULT NULL,
    p_source_type        TEXT DEFAULT NULL,
    p_receipt_image_url  TEXT DEFAULT NULL
)
RETURNS public.transactions
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
    v_user_id        UUID := auth.uid();
    v_old            public.transactions;
    v_cat_type       TEXT;
    v_new_is_active  BOOLEAN;
    v_old_signed     NUMERIC;
    v_new_signed     NUMERIC;
    v_net_delta      NUMERIC;
    v_result         public.transactions;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna tidak terautentikasi';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Nominal transaksi harus lebih dari 0';
    END IF;

    IF p_type NOT IN ('income', 'expense') THEN
        RAISE EXCEPTION 'Tipe transaksi tidak valid: %', p_type;
    END IF;

    IF p_transaction_date IS NULL THEN
        RAISE EXCEPTION 'Tanggal transaksi wajib diisi';
    END IF;

    -- Lock transaksi lama
    SELECT *
    INTO v_old
    FROM public.transactions t
    WHERE t.id = p_id
      AND t.user_id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Transaksi tidak ditemukan';
    END IF;

    -- Validasi kategori baru
    SELECT c.type
    INTO v_cat_type
    FROM public.categories c
    WHERE c.id = p_category_id
      AND (c.user_id = v_user_id OR (c.is_default = TRUE AND c.user_id IS NULL));

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kategori tidak ditemukan';
    END IF;

    IF v_cat_type <> p_type THEN
        RAISE EXCEPTION 'Kategori tidak sesuai dengan tipe transaksi';
    END IF;

    v_old_signed := CASE WHEN v_old.type = 'income' THEN v_old.amount ELSE -v_old.amount END;
    v_new_signed := CASE WHEN p_type = 'income' THEN p_amount ELSE -p_amount END;

    IF v_old.wallet_id = p_wallet_id THEN
        -- Dompet sama: izinkan edit transaksi historis meski dompet sudah nonaktif
        PERFORM w.id
        FROM public.wallets w
        WHERE w.id = p_wallet_id
          AND w.user_id = v_user_id
        FOR UPDATE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Dompet tidak ditemukan';
        END IF;

        v_net_delta := v_new_signed - v_old_signed;
        IF v_net_delta <> 0 THEN
            UPDATE public.wallets
            SET initial_balance = initial_balance + v_net_delta
            WHERE id = p_wallet_id
              AND user_id = v_user_id;
        END IF;
    ELSE
        -- Pindah dompet: lock deterministik berdasarkan urutan id ASC agar bebas deadlock
        PERFORM w.id
        FROM public.wallets w
        WHERE w.user_id = v_user_id
          AND w.id IN (v_old.wallet_id, p_wallet_id)
        ORDER BY w.id ASC
        FOR UPDATE;

        SELECT w.is_active
        INTO v_new_is_active
        FROM public.wallets w
        WHERE w.id = p_wallet_id
          AND w.user_id = v_user_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Dompet tujuan tidak ditemukan';
        END IF;

        IF NOT v_new_is_active THEN
            RAISE EXCEPTION 'Dompet tujuan yang dipilih sedang nonaktif';
        END IF;

        -- Revert delta lama dari dompet asal
        UPDATE public.wallets
        SET initial_balance = initial_balance - v_old_signed
        WHERE id = v_old.wallet_id
          AND user_id = v_user_id;

        -- Apply delta baru ke dompet tujuan
        UPDATE public.wallets
        SET initial_balance = initial_balance + v_new_signed
        WHERE id = p_wallet_id
          AND user_id = v_user_id;
    END IF;

    UPDATE public.transactions
    SET
        category_id       = p_category_id,
        wallet_id         = p_wallet_id,
        amount            = p_amount,
        transaction_date  = p_transaction_date,
        type              = p_type,
        description       = NULLIF(BTRIM(p_description), ''),
        source_type       = COALESCE(NULLIF(BTRIM(p_source_type), ''), v_old.source_type),
        receipt_image_url = p_receipt_image_url
    WHERE id = p_id
      AND user_id = v_user_id
    RETURNING * INTO v_result;

    RETURN v_result;
END;
$$;

-- -----------------------------------------------------------------------------
-- 3. delete_transaction_atomic
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.delete_transaction_atomic(
    p_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
    v_user_id  UUID := auth.uid();
    v_old      public.transactions;
    v_revert   NUMERIC;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna tidak terautentikasi';
    END IF;

    SELECT *
    INTO v_old
    FROM public.transactions t
    WHERE t.id = p_id
      AND t.user_id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Transaksi tidak ditemukan';
    END IF;

    PERFORM w.id
    FROM public.wallets w
    WHERE w.id = v_old.wallet_id
      AND w.user_id = v_user_id
    FOR UPDATE;

    v_revert := CASE WHEN v_old.type = 'income' THEN -v_old.amount ELSE v_old.amount END;

    UPDATE public.wallets
    SET initial_balance = initial_balance + v_revert
    WHERE id = v_old.wallet_id
      AND user_id = v_user_id;

    DELETE FROM public.transactions
    WHERE id = p_id
      AND user_id = v_user_id;

    RETURN jsonb_build_object('success', TRUE, 'id', p_id);
END;
$$;

-- -----------------------------------------------------------------------------
-- 4. create_transactions_batch_atomic
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_transactions_batch_atomic(
    p_items JSONB
)
RETURNS SETOF public.transactions
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
    v_user_id         UUID := auth.uid();
    v_item            JSONB;
    v_idx             INT := 0;
    v_amount          NUMERIC;
    v_type            TEXT;
    v_wallet_id       UUID;
    v_category_id     BIGINT;
    v_tx_date         TIMESTAMPTZ;
    v_cat_type        TEXT;
    v_expected_count  INT;
    v_locked_count    INT;
    v_inactive_count  INT;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna tidak terautentikasi';
    END IF;

    IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array' OR jsonb_array_length(p_items) = 0 THEN
        RAISE EXCEPTION 'Daftar transaksi batch tidak boleh kosong';
    END IF;

    -- Validasi setiap elemen terlebih dahulu
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_idx := v_idx + 1;
        v_amount := (v_item->>'amount')::NUMERIC;
        v_type := v_item->>'type';
        v_wallet_id := (v_item->>'wallet_id')::UUID;
        v_category_id := (v_item->>'category_id')::BIGINT;
        v_tx_date := (v_item->>'transaction_date')::TIMESTAMPTZ;

        IF v_amount IS NULL OR v_amount <= 0 THEN
            RAISE EXCEPTION 'Item ke-% memiliki nominal tidak valid (harus > 0)', v_idx;
        END IF;

        IF v_type IS NULL OR v_type NOT IN ('income', 'expense') THEN
            RAISE EXCEPTION 'Item ke-% memiliki tipe tidak valid: %', v_idx, v_type;
        END IF;

        IF v_wallet_id IS NULL THEN
            RAISE EXCEPTION 'Item ke-% belum memiliki dompet', v_idx;
        END IF;

        IF v_category_id IS NULL THEN
            RAISE EXCEPTION 'Item ke-% belum memiliki kategori', v_idx;
        END IF;

        IF v_tx_date IS NULL THEN
            RAISE EXCEPTION 'Item ke-% belum memiliki tanggal transaksi', v_idx;
        END IF;

        SELECT c.type
        INTO v_cat_type
        FROM public.categories c
        WHERE c.id = v_category_id
          AND (c.user_id = v_user_id OR (c.is_default = TRUE AND c.user_id IS NULL));

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Kategori pada item ke-% tidak ditemukan', v_idx;
        END IF;

        IF v_cat_type <> v_type THEN
            RAISE EXCEPTION 'Kategori pada item ke-% tidak sesuai dengan tipe transaksi', v_idx;
        END IF;
    END LOOP;

    -- Hitung jumlah distinct wallet_id yang diminta
    SELECT COUNT(DISTINCT (elem->>'wallet_id')::UUID)
    INTO v_expected_count
    FROM jsonb_array_elements(p_items) AS elem;

    -- Lock seluruh dompet secara deterministik (ORDER BY id ASC)
    PERFORM w.id
    FROM public.wallets w
    WHERE w.user_id = v_user_id
      AND w.id IN (
          SELECT DISTINCT (elem->>'wallet_id')::UUID
          FROM jsonb_array_elements(p_items) AS elem
      )
    ORDER BY w.id ASC
    FOR UPDATE;

    GET DIAGNOSTICS v_locked_count = ROW_COUNT;

    IF v_locked_count <> v_expected_count THEN
        RAISE EXCEPTION 'Satu atau lebih dompet pada batch tidak ditemukan';
    END IF;

    SELECT COUNT(*)
    INTO v_inactive_count
    FROM public.wallets w
    WHERE w.user_id = v_user_id
      AND w.is_active = FALSE
      AND w.id IN (
          SELECT DISTINCT (elem->>'wallet_id')::UUID
          FROM jsonb_array_elements(p_items) AS elem
      );

    IF v_inactive_count > 0 THEN
        RAISE EXCEPTION 'Satu atau lebih dompet pada batch sedang nonaktif';
    END IF;

    -- Update saldo per dompet berdasarkan agregat delta
    UPDATE public.wallets w
    SET initial_balance = w.initial_balance + agg.delta
    FROM (
        SELECT
            (elem->>'wallet_id')::UUID AS wallet_id,
            SUM(
                CASE
                    WHEN (elem->>'type') = 'income' THEN (elem->>'amount')::NUMERIC
                    ELSE -(elem->>'amount')::NUMERIC
                END
            ) AS delta
        FROM jsonb_array_elements(p_items) AS elem
        GROUP BY (elem->>'wallet_id')::UUID
    ) AS agg
    WHERE w.id = agg.wallet_id
      AND w.user_id = v_user_id;

    -- Bulk insert seluruh item dan kembalikan baris baru
    RETURN QUERY
    INSERT INTO public.transactions (
        id,
        user_id,
        category_id,
        wallet_id,
        amount,
        transaction_date,
        type,
        description,
        source_type,
        receipt_image_url
    )
    SELECT
        COALESCE(NULLIF(BTRIM(elem->>'id'), '')::UUID, gen_random_uuid()),
        v_user_id,
        (elem->>'category_id')::BIGINT,
        (elem->>'wallet_id')::UUID,
        (elem->>'amount')::NUMERIC,
        (elem->>'transaction_date')::TIMESTAMPTZ,
        elem->>'type',
        NULLIF(BTRIM(elem->>'description'), ''),
        COALESCE(NULLIF(BTRIM(elem->>'source_type'), ''), 'app'),
        NULLIF(BTRIM(elem->>'receipt_image_url'), '')
    FROM jsonb_array_elements(p_items) AS elem
    RETURNING *;
END;
$$;

-- -----------------------------------------------------------------------------
-- 5. transfer_funds_atomic
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.transfer_funds_atomic(
    p_from_wallet_id  UUID,
    p_to_wallet_id    UUID,
    p_amount          NUMERIC,
    p_note            TEXT DEFAULT NULL
)
RETURNS public.wallet_transfers
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
    v_user_id       UUID := auth.uid();
    v_from_balance  NUMERIC;
    v_from_active   BOOLEAN;
    v_to_active     BOOLEAN;
    v_transfer      public.wallet_transfers;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna tidak terautentikasi';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Jumlah transfer harus lebih dari 0';
    END IF;

    IF p_from_wallet_id = p_to_wallet_id THEN
        RAISE EXCEPTION 'Dompet asal dan tujuan tidak boleh sama';
    END IF;

    -- Lock kedua dompet secara deterministik (ORDER BY id ASC) agar bebas deadlock
    PERFORM w.id
    FROM public.wallets w
    WHERE w.user_id = v_user_id
      AND w.id IN (p_from_wallet_id, p_to_wallet_id)
    ORDER BY w.id ASC
    FOR UPDATE;

    SELECT w.initial_balance, w.is_active
    INTO v_from_balance, v_from_active
    FROM public.wallets w
    WHERE w.id = p_from_wallet_id
      AND w.user_id = v_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Dompet asal tidak ditemukan';
    END IF;

    IF NOT v_from_active THEN
        RAISE EXCEPTION 'Dompet asal sedang nonaktif';
    END IF;

    SELECT w.is_active
    INTO v_to_active
    FROM public.wallets w
    WHERE w.id = p_to_wallet_id
      AND w.user_id = v_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Dompet tujuan tidak ditemukan';
    END IF;

    IF NOT v_to_active THEN
        RAISE EXCEPTION 'Dompet tujuan sedang nonaktif';
    END IF;

    IF v_from_balance < p_amount THEN
        RAISE EXCEPTION 'Saldo dompet tidak mencukupi. Saldo saat ini: %', TRIM(TO_CHAR(v_from_balance, 'FM999999999999999990'));
    END IF;

    UPDATE public.wallets
    SET initial_balance = initial_balance - p_amount
    WHERE id = p_from_wallet_id
      AND user_id = v_user_id;

    UPDATE public.wallets
    SET initial_balance = initial_balance + p_amount
    WHERE id = p_to_wallet_id
      AND user_id = v_user_id;

    INSERT INTO public.wallet_transfers (
        user_id,
        from_wallet_id,
        to_wallet_id,
        amount,
        note
    )
    VALUES (
        v_user_id,
        p_from_wallet_id,
        p_to_wallet_id,
        p_amount,
        NULLIF(BTRIM(p_note), '')
    )
    RETURNING * INTO v_transfer;

    RETURN v_transfer;
END;
$$;

-- =============================================================================
-- GRANTS (Hanya user terautentikasi yang boleh mengeksekusi RPC)
-- =============================================================================
REVOKE ALL ON FUNCTION public.create_transaction_atomic(BIGINT, UUID, NUMERIC, TIMESTAMPTZ, TEXT, TEXT, TEXT, TEXT, UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.update_transaction_atomic(UUID, BIGINT, UUID, NUMERIC, TIMESTAMPTZ, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.delete_transaction_atomic(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.create_transactions_batch_atomic(JSONB) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.transfer_funds_atomic(UUID, UUID, NUMERIC, TEXT) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.create_transaction_atomic(BIGINT, UUID, NUMERIC, TIMESTAMPTZ, TEXT, TEXT, TEXT, TEXT, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_transaction_atomic(UUID, BIGINT, UUID, NUMERIC, TIMESTAMPTZ, TEXT, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_transaction_atomic(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_transactions_batch_atomic(JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.transfer_funds_atomic(UUID, UUID, NUMERIC, TEXT) TO authenticated;
