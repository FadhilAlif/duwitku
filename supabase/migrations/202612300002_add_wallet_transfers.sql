-- =============================================================================
-- Duwitku Migration 0002: Tabel Additive wallet_transfers & RLS Policy
-- Tanggal: 2026-12-30
--
-- Catatan:
-- - 100% additive: aman dijalankan pada Supabase Staging maupun Production.
-- - Tidak mengubah atau menghapus tabel/kolom eksisting (aman untuk duwitku-bot).
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.wallet_transfers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    from_wallet_id  UUID NOT NULL REFERENCES public.wallets(id),
    to_wallet_id    UUID NOT NULL REFERENCES public.wallets(id),
    amount          NUMERIC NOT NULL CHECK (amount > 0),
    note            TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT wallet_transfers_distinct_wallets CHECK (from_wallet_id <> to_wallet_id)
);

CREATE INDEX IF NOT EXISTS idx_wallet_transfers_user_created
    ON public.wallet_transfers (user_id, created_at DESC);

ALTER TABLE public.wallet_transfers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS wallet_transfers_select_own ON public.wallet_transfers;
DROP POLICY IF EXISTS wallet_transfers_insert_own ON public.wallet_transfers;

CREATE POLICY wallet_transfers_select_own ON public.wallet_transfers
    FOR SELECT TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY wallet_transfers_insert_own ON public.wallet_transfers
    FOR INSERT TO authenticated
    WITH CHECK (
        auth.uid() = user_id
        AND EXISTS (
            SELECT 1 FROM public.wallets w
            WHERE w.id = from_wallet_id AND w.user_id = auth.uid()
        )
        AND EXISTS (
            SELECT 1 FROM public.wallets w
            WHERE w.id = to_wallet_id AND w.user_id = auth.uid()
        )
    );
