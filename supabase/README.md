# Panduan Migrasi Database Supabase — Duwitku v4

Folder ini berisi skrip SQL berversi untuk membangun dan memperbarui backend PostgreSQL **Duwitku** secara aman tanpa mengganggu repositori eksternal **`duwitku-bot`**.

## Daftar File Migrasi

| Urutan | File | Sifat | Kegunaan |
|--------|------|-------|----------|
| 1 | `migrations/202612300001_baseline_schema_and_rls.sql` | Idempotent | DDL 7 tabel eksisting, indexes performa, RLS policies (`BR-01`, `BR-09`), & seed kategori bawaan untuk project baru/staging |
| 2 | `migrations/202612300002_add_wallet_transfers.sql` | **Additive** | Menambahkan tabel `wallet_transfers` beserta index & RLS policy (`BR-05`) |
| 3 | `migrations/202612300003_atomic_rpcs.sql` | **Additive** | Menambahkan 5 fungsi Postgres RPC atomik (`create`, `update`, `delete`, `batch`, `transfer`) tanpa DB trigger |

> **Penting — Kompatibilitas `duwitku-bot`**:  
> Migrasi `0003` **sengaja tidak memasang DB trigger otomatis** pada tabel `transactions`, karena `duwitku-bot` (`index.js:447–491`) saat ini meng-update `wallets.initial_balance` secara manual. Dengan pendekatan RPC, aplikasi Flutter v4 menjadi 100% atomik sekaligus bebas risiko *double-deduct* / *double-credit*.

---

## Cara Menjalankan Migrasi

### Opsi A — Supabase Staging Baru (Direkomendasikan untuk Pengembangan v4)
1. Buat project Supabase baru (mis. `duwitku-staging`) di [Supabase Dashboard](https://supabase.com/dashboard).
2. Buka **SQL Editor** → jalankan file secara berurutan:
   - `202612300001_baseline_schema_and_rls.sql`
   - `202612300002_add_wallet_transfers.sql`
   - `202612300003_atomic_rpcs.sql`
   *(Atau via Supabase CLI: `supabase db push` setelah `supabase link`.)*
3. Buat Storage Bucket publik/privat bernama `duwitku-receipt` dengan policy path `<auth.uid()>/...`.
4. Isi `.env` lokal Anda dengan URL & anon key milik **staging** untuk menguji fitur v4 tanpa menyentuh data pribadi lama.

### Opsi B — Supabase Production Eksisting (Data Lama 100% Aman)
Jika ingin langsung menguji branch `reengineer/v4` terhadap database aktif yang sudah berisi riwayat bulan sebelumnya:
- **Jangan** menjalankan ulang `0001` kecuali hanya untuk referensi.
- Cukup jalankan **`202612300002_add_wallet_transfers.sql`** lalu **`202612300003_atomic_rpcs.sql`** di SQL Editor.
- Kedua file tersebut **100% additive**: tidak menghapus, tidak me-rename kolom, tidak mengubah saldo, dan tidak mengganggu `duwitku-bot`.

---

## Verifikasi Setelah Migrasi

Jalankan query berikut di **SQL Editor** untuk memastikan ke-5 RPC dan tabel `wallet_transfers` aktif:

```sql
SELECT proname
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND proname LIKE '%_atomic'
ORDER BY proname;

SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename = 'wallet_transfers';
```

Hasil yang diharapkan: 5 baris fungsi (`create_transaction_atomic`, `create_transactions_batch_atomic`, `delete_transaction_atomic`, `transfer_funds_atomic`, `update_transaction_atomic`) dan `wallet_transfers` dengan `rowsecurity = true`.

---

## Catatan Pengujian `duwitku-bot` di Staging
Jika suatu saat Anda menjalankan instance `duwitku-bot` terhadap Supabase Staging, periksa nilai `defaultCategoryIncome` (`28`) dan `defaultCategoryExpense` (`29`) di `index.js` bot agar cocok dengan ID kategori hasil seed di staging.

---

## Supabase Edge Functions (Gemini AI Proxy)

Seluruh pemanggilan Google Gemini API dipindahkan dari aplikasi Flutter ke Edge Functions agar **`GEMINI_API_KEY` tidak lagi dibundel di APK** (`BR-13`).

| Fungsi | Path | Kegunaan |
|--------|------|----------|
| `analyze-receipt` | `/functions/v1/analyze-receipt` | OCR & ekstraksi transaksi dari foto struk |
| `analyze-voice` | `/functions/v1/analyze-voice` | Ekstraksi transaksi dari transkrip suara |
| `ai-chat` | `/functions/v1/ai-chat` | Asisten chat keuangan AI (siap dipakai di P3) |

### Setup Secret & Deploy via Supabase CLI

```bash
# 1. Login & link ke project Supabase (staging atau production)
supabase login
supabase link --project-ref <YOUR_PROJECT_REF>

# 2. Simpan API key Gemini sebagai secret di server (JANGAN masukkan ke .env client)
supabase secrets set GEMINI_API_KEY=<YOUR_GEMINI_API_KEY>

# Opsional: override model default (default: gemini-3.5-flash-lite)
# supabase secrets set GEMINI_MODEL=gemini-3.5-flash-lite

# 3. Deploy ketiga Edge Functions
supabase functions deploy analyze-receipt
supabase functions deploy analyze-voice
supabase functions deploy ai-chat
```

Semua fungsi secara otomatis memverifikasi JWT pengguna (`Authorization: Bearer <supabase_jwt>`), memuat kategori & dompet aktif menggunakan RLS pengguna tersebut, dan mengembalikan format error standar `{ "success": false, "code", "message", "errors" }`.

