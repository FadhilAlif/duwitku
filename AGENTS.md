# AGENTS.md — Duwitku (Flutter + Supabase)
### Panduan Arsitektur, Kontrak Teknis, dan Batasan Sistem untuk AI Coding Agent & Developer

> **Instruksi Operasional AI Agent**:
> 1. Sebelum menulis atau memodifikasi kode apa pun, **baca seluruh aturan di dokumen ini** — terutama Bab 3 (Hard Boundaries bertanda ❌).
> 2. Periksa `docs/PROGRESS.md` untuk melihat fase yang sedang aktif dan jangan melompati prasyarat fase sebelumnya.
> 3. Patuhi kontrak skema aktual (Bab 4), kontrak RPC/Edge (Bab 5), aturan bisnis `BR-01` s/d `BR-16` (Bab 6), serta konvensi penamaan (Bab 10).
> 4. Setiap selesai mengerjakan satu task, jalankan `flutter analyze` dan `flutter test`, lalu perbarui status checkbox di `docs/PROGRESS.md`.

---

## 1. Konteks Proyek & Ringkasan Teknis

**Duwitku** adalah aplikasi manajemen keuangan pribadi lintas platform (Android & iOS) yang terhubung dengan ekosistem **WhatsApp Bot (`duwitku-bot`)** melalui database Supabase yang sama:
- **Tujuan Sistem**: Mencatat pemasukan/pengeluaran (manual, scan struk OCR, input suara, chat AI, dan WhatsApp Bot), mengelola multi-dompet & grup dompet, merencanakan anggaran bulanan, menganalisis tren keuangan, dan mengekspor laporan CSV/PDF.
- **Arsitektur Target (v4.0)**: Layered + Feature-First Architecture (`core/`, `domain/`, `data/`, `ui/core/`, `ui/features/`) dengan **Riverpod 3** sebagai state management dan Dependency Injection tunggal.
- **Mobile Stack**: Flutter SDK `^3.9.2` (Dart 3), `flutter_riverpod` v3, `go_router` v17, `dio`, `flex_color_scheme`, `fl_chart`, `flutter_slidable`, `skeletonizer`, `grouped_list`, `speech_to_text`, `camera`, `flutter_image_compress`, `csv`, `pdf`, `share_plus`.
- **Backend & AI Stack**: **Supabase** (Auth, PostgreSQL + RLS + Realtime + Storage `duwitku-receipt` + PostgreSQL RPC + Edge Functions Deno/TS) dan **Google Gemini 2.5 Flash**.
- **Workflow Pengembangan (Hybrid)**:
  - **Local (HP fisik / Emulator)** wajib untuk rombak UI (*Hot Reload*), test kamera/mikrofon, Google Sign-In, share sheet PDF/CSV, dan build rilis.
  - **Remote / CI** ideal untuk refactor arsitektur, bugfix logic, migrasi SQL, penulisan unit/widget test, serta verifikasi `flutter analyze` dan `flutter test`.
- **Target Git Branching**: Jangan menimpa `main` atau `development` secara langsung. Seluruh pekerjaan re-engineering v4 dilakukan melalui branch `reengineer/v4` dan PR kecil per task.

---

## 2. Struktur Direktori Repositori

### 2.1 Kondisi Eksisting (v3.0.0) & Folder Baru Dokumentasi
```text
duwitku/
├── AGENTS.md                        ← File panduan utama ini
├── README.md                        ← Panduan setup umum (perlu disinkronkan dengan skema aktual)
├── pubspec.yaml                     ← Dependency Flutter (perlu bersihkan 7 paket tak terpakai)
├── analysis_options.yaml            ← Aturan lint Dart (perlu diperketat di P0)
├── .env.example                     ← Template konfigurasi lokal (jangan commit .env)
├── docs/                            ← Paket dokumentasi lengkap v3 As-Is & v4 To-Be
│   ├── PRD.md
│   ├── ARCHITECTURE.md
│   ├── USER_FLOW.md
│   ├── USER_STORY.md
│   ├── USER_GUIDE.md
│   ├── PROGRESS.md
│   └── AI_AGENT_PROMPT_GUIDE.md
├── assets/                          ← Logo, ikon, & screenshots
├── android/ & ios/                  ← Konfigurasi platform native
└── lib/                             ← Struktur v3 (controllers, models, presenters, providers, repositories, services, utils, views, widgets)
```

### 2.2 Struktur Target Re-Engineering (v4.0)
```text
duwitku/
├── supabase/
│   ├── migrations/                  ← DDL tabel, RLS policies, & Postgres RPC functions
│   └── functions/                   ← Edge Functions: analyze-receipt, analyze-voice, ai-chat
├── .github/workflows/ci.yml         ← GitHub Actions: flutter analyze & flutter test
├── lib/
│   ├── main.dart
│   ├── core/                        ← config, providers (auth/supabase), router (StatefulShellRoute), utils
│   ├── domain/                      ← models (immutable), use_cases (pure Dart calculators/savers)
│   ├── data/                        ← services (AiProxy, Storage, Camera, Speech, LocalPrefs), repositories (DI)
│   └── ui/
│       ├── core/                    ← theme (AppTheme, DuwitkuColors), shared widgets
│       └── features/                ← auth, home, transactions, finance_hub, analytics, budget, wallet, ai_input, profile
└── test/                            ← domain/, data/, ui/
```

---

## 3. Aturan Arsitektur yang TIDAK BOLEH Dilanggar (Hard Boundaries)

### A. Aturan Basis Data, Supabase & Kompatibilitas `duwitku-bot`
- ❌ **Dilarang** mengubah nama atau menghapus tabel/kolom eksisting (`profiles`, `wallets`, `wallet_groups`, `wallet_group_members`, `categories`, `transactions`, `budgets`) tanpa koordinasi migrasi di repositori `duwitku-bot`.
- ❌ **Dilarang** melakukan *read-modify-write* saldo dompet di sisi client Dart pada fitur baru maupun hasil refactor (wajib pakai Postgres RPC atomik di server).
- ❌ **Dilarang** menggunakan `Stream.periodic` (polling) ke API Supabase seperti yang sebelumnya ada pada `CategoryRepository`.
- ❌ **Dilarang** mengunduh seluruh riwayat transaksi sepanjang masa ke RAM untuk sekadar menyaring satu bulan atau satu dompet (filter tanggal/wallet wajib diterapkan di sisi server).
- ✅ **Boleh & wajib** menambahkan perubahan skema secara *additive* (contoh: tabel `wallet_transfers`, RPC, index, constraint) dan menyimpannya sebagai file SQL berversi di `supabase/migrations/`.
- ❌ **Dilarang** memasang DB trigger otomatis pengubah saldo pada tabel `transactions` selama `duwitku-bot` masih meng-update `wallets.initial_balance` secara manual (`index.js:447–491`, terkonfirmasi 2026-12-30) — gunakan 5 Postgres RPC atomik untuk mencegah *double-deduct*.

### B. Aturan Layer UI, State Management & Navigasi
- ❌ **Dilarang** memanggil `Supabase.instance.client` secara langsung di file UI (`lib/views/` atau `lib/ui/`). Seluruh akses data wajib lewat `Provider`/`Notifier` → `Repository`.
- ❌ **Dilarang** menulis warna hardcoded (`Color(0xFF...)`, `Colors.green`, `Colors.red`, `Colors.black`) pada layar baru/hasil rombak v4. Gunakan token dari `Theme.of(context).colorScheme` atau `ThemeExtension<DuwitkuColors>`.
- ❌ **Dilarang** memutasi list milik provider secara langsung di dalam method `build()` (contoh: `budgets.sort()` di tempat — salin dulu dengan `[...budgets]..sort(...)`).
- ❌ **Dilarang** memanggil `setState()` di dalam async callback (termasuk listener `speech_to_text` dan kamera) tanpa pengecekan `if (!mounted) return;`.
- ❌ **Dilarang** mencampur `Navigator.push(MaterialPageRoute(...))` dengan `GoRouter` untuk navigasi layar utama; seluruh route baru wajib terdaftar di `GoRouter`.
- ❌ **Dilarang** membuat file screen monolitik > 400 baris atau menduplikasi layar seperti `receipt_review_screen.dart` dan `voice_input_review_screen.dart`.
- ✅ **Wajib** menjaga agar seluruh aksi mutasi (Simpan, Perbarui, Transfer, Hapus) memiliki state loading guard anti *double-submit* (`BR-11`) dan menampilkan feedback error yang jelas (jangan menelan error dengan `catch (e) {}` kosong).
- ✅ **Wajib** membuat semua provider data bergantung pada `currentUserIdProvider` agar logout/ganti akun otomatis mereset seluruh cache dan stream (`BR-16`).

### C. Manajemen Konfigurasi & Keamanan Kredensial
- ❌ **Dilarang keras** melakukan hardcode API key, URL rahasia, JWT secret, atau password di dalam kode Dart maupun SQL.
- ❌ **Dilarang keras** men-commit file `.env`, keystore release (`.jks`, `key.properties`), atau service role key ke Git.
- ❌ **Dilarang** mem-bundle `GEMINI_API_KEY` di client `.env` asset APK pada arsitektur target v4 (`BR-13`). Seluruh pemanggilan Gemini AI wajib melewati **Supabase Edge Functions** yang memverifikasi JWT pengguna.
- ✅ **Diizinkan di client `.env`**: hanya `SUPABASE_URL`, `SUPABASE_ANON_KEY`, dan `GOOGLE_CLIENT_ID` (dengan RLS wajib aktif di semua tabel PostgreSQL).

---

## 4. Skema Database Referensi (Aktual + Additive v4)

> Skema berikut mencerminkan **struktur kolom aktual yang dipakai model Dart di `lib/models/`** (bukan skema usang di `README.md` v3).

```sql
-- 1. PROFILES
CREATE TABLE profiles (
    id                 UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email              TEXT UNIQUE,
    display_name       TEXT,
    phone_number       TEXT,           -- Wajib format normalisasi 628... untuk duwitku-bot
    default_wallet_id  UUID NULL,      -- FK -> wallets(id)
    updated_at         TIMESTAMPTZ
);

-- 2. WALLETS
CREATE TABLE wallets (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    name             TEXT NOT NULL,
    initial_balance  NUMERIC NOT NULL DEFAULT 0, -- Menyimpan saldo berjalan aktual saat ini
    type             TEXT NOT NULL CHECK (type IN ('bank', 'cash', 'e_wallet', 'investment', 'other')),
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ DEFAULT now()
);

-- 3. WALLET GROUPS & MEMBERS
CREATE TABLE wallet_groups (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE wallet_group_members (
    group_id   UUID NOT NULL REFERENCES wallet_groups(id) ON DELETE CASCADE,
    wallet_id  UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    PRIMARY KEY (group_id, wallet_id)
);

-- 4. CATEGORIES
CREATE TABLE categories (
    id          BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    user_id     UUID NULL REFERENCES profiles(id) ON DELETE CASCADE, -- NULL jika is_default = true
    name        TEXT NOT NULL,
    type        TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    icon_name   TEXT,
    is_default  BOOLEAN NOT NULL DEFAULT FALSE
);

-- 5. TRANSACTIONS
CREATE TABLE transactions (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id            UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    category_id        BIGINT NOT NULL REFERENCES categories(id),
    wallet_id          UUID NOT NULL REFERENCES wallets(id),
    amount             NUMERIC NOT NULL CHECK (amount > 0),
    transaction_date   TIMESTAMPTZ NOT NULL,
    type               TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    description        TEXT,
    source_type        TEXT NOT NULL, -- 'app','receipt_scan','chat_prompt','voice_input','initial' (+ 'whatsapp' dari bot)
    receipt_image_url  TEXT
);

-- 6. BUDGETS
CREATE TABLE budgets (
    id            BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    user_id       UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    category_id   BIGINT NOT NULL REFERENCES categories(id),
    amount_limit  NUMERIC NOT NULL CHECK (amount_limit > 0),
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL
);

-- 7. WALLET TRANSFERS (Target v4 — Additive)
CREATE TABLE wallet_transfers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    from_wallet_id  UUID NOT NULL REFERENCES wallets(id),
    to_wallet_id    UUID NOT NULL REFERENCES wallets(id),
    amount          NUMERIC NOT NULL CHECK (amount > 0),
    note            TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (from_wallet_id <> to_wallet_id)
);
```

- **Storage Bucket**: `duwitku-receipt` dengan path `<user_id>/<uuid>.jpg`.
- **Aturan Total Aset (`BR-06`)**: `SUM(wallets.initial_balance)` khusus untuk dompet dengan `is_active = true`.

---

## 5. Kontrak RPC, Edge Functions & Error Standard (Target v4)

### 5.1 Supabase PostgreSQL RPC Contracts (Atomik)
| Nama RPC | Input Parameters | Fungsi & Transaksi DB | Output |
|----------|------------------|-----------------------|--------|
| `create_transaction_atomic` | `p_id`, `p_category_id`, `p_wallet_id`, `p_amount`, `p_transaction_date`, `p_type`, `p_description`, `p_source_type`, `p_receipt_image_url` | Validasi `auth.uid()`, `amount > 0`, kepemilikan wallet/category; update saldo wallet; insert transaksi | Row `transactions` baru |
| `update_transaction_atomic` | `p_id` + field terbaru | Lock row lama & wallet terkait; revert delta lama, apply delta baru (dukung pindah wallet); update transaksi | Row `transactions` terbarui |
| `delete_transaction_atomic` | `p_id` | Lock row & wallet; revert saldo wallet; delete transaksi | `{ "success": true }` |
| `create_transactions_batch_atomic` | `p_items JSONB` | Validasi semua item; agregasi delta saldo per wallet; update wallet & bulk insert transaksi dalam 1 transaksi DB | List row `transactions` baru |
| `transfer_funds_atomic` | `p_from_wallet_id`, `p_to_wallet_id`, `p_amount`, `p_note` | Lock kedua wallet (`FOR UPDATE`); cek `balance >= amount`; debit/kredit saldo; insert `wallet_transfers` | Row `wallet_transfers` baru |

### 5.2 Supabase Edge Functions Contracts (`/functions/v1/...`)
| Endpoint | Auth Header | Request Payload | Response `200 OK` |
|----------|-------------|-----------------|-------------------|
| `POST /functions/v1/analyze-receipt` | `Bearer <supabase_jwt>` | `{ "image_base64": "...", "mime_type": "image/jpeg" }` | `{ "success": true, "items": [{ "description", "amount", "type", "category_id", "wallet_id" }] }` |
| `POST /functions/v1/analyze-voice` | `Bearer <supabase_jwt>` | `{ "transcript": "Beli kopi 18 ribu pakai Gopay" }` | `{ "success": true, "items": [{ "description", "amount", "type", "category_id", "wallet_id" }] }` |
| `POST /functions/v1/ai-chat` | `Bearer <supabase_jwt>` | `{ "message": "...", "history": [...] }` | `{ "success": true, "reply": "...", "suggested_items": [...] }` |

### 5.3 Format Standard Error Response (Edge Functions & Client Mapping)
```json
{
  "success": false,
  "code": "VALIDATION_ERROR",
  "message": "Pesan ringkas ramah pengguna dalam Bahasa Indonesia",
  "errors": [
    "Detail error spesifik yang aman ditampilkan"
  ]
}
```
Di sisi Flutter, semua exception repository/service dipetakan ke model failure terstruktur (`AppFailure` / pesan Bahasa Indonesia ramah user) sebelum ditampilkan di UI.

---

## 6. Aturan Bisnis Inti (Ringkasan `BR-01` s/d `BR-16`)

| Kode | Aturan Wajib | Lokasi Penegakan |
|------|--------------|------------------|
| **BR-01** | Isolasi data per user (`user_id = auth.uid()`), kecuali kategori bawaan | Supabase RLS |
| **BR-02** | Nominal transaksi & transfer wajib `> 0` | Form UI + RPC / CHECK |
| **BR-03** | Transaksi wajib punya 1 `category_id` sesuai tipe & 1 `wallet_id` aktif valid | Form UI + RPC |
| **BR-04** | Mutasi transaksi & saldo dompet wajib atomik dalam 1 transaksi DB | Postgres RPC |
| **BR-05** | Transfer antar dompet: asal ≠ tujuan, saldo cukup, atomik, catat `wallet_transfers` | Form UI + RPC |
| **BR-06** | Total Aset di semua layar = `SUM(initial_balance)` untuk `is_active = true` | Domain Calculator / Provider |
| **BR-07** | Filter layar Transaksi tidak memengaruhi metrik Beranda | Riverpod (`homeSelectedMonthProvider`) |
| **BR-08** | Export CSV/PDF hanya memproses daftar transaksi sesuai filter aktif | `ExportHelper` |
| **BR-09** | Kategori bawaan (`is_default = true`) bersifat read-only | UI + Repo + RLS |
| **BR-10** | Nomor WA wajib dinormalisasi ke `628...` di onboarding & edit profil; onboarding pakai `.upsert()` | `PhoneNormalizer` + `ProfileRepo` |
| **BR-11** | Semua aksi simpan/transfer/hapus punya loading guard anti double-submit | ViewModel / View |
| **BR-12** | Semua aksi hapus wajib melalui dialog konfirmasi menyebut item spesifik | UI Dialog (`MOD-05`) |
| **BR-13** | Zero `GEMINI_API_KEY` di APK; upload foto struk hanya setelah OCR sukses / hapus bila gagal | Edge Functions + `ReceiptStorageService` |
| **BR-14** | Parsing `source_type` wajib punya fallback aman (tidak throw exception pada `'whatsapp'`) | `Transaction.fromJson` |
| **BR-15** | Overlap tanggal anggaran inklusif & `daysRemaining` pakai tanggal kalender tanpa jam | `BudgetRepository` + `BudgetCalculator` |
| **BR-16** | Logout / ganti akun wajib reset seluruh cache & stream via `currentUserIdProvider` | Riverpod Provider Graph |

*(Rincian error response dan skenario pengujian tiap aturan tersedia di `docs/PRD.md` Bab 5.8 dan `docs/USER_STORY.md`.)*

---

## 7. Pola Desain Internal Flutter (Target v4)

```text
View (ConsumerWidget / ConsumerStatefulWidget)
      │  watch immutable state / panggil aksi user
      ▼
ViewModel (Riverpod Notifier / AsyncNotifier)
      │  orchestrate loading guard, validasi UI, panggil UseCase / Repo
      ▼
UseCase (opsional — hanya untuk logika kompleks / lintas repo, pure Dart)
      │  contoh: AnalyticsCalculator, BudgetProgressCalculator, BatchTransactionSaver
      ▼
Repository (terima dependency via constructor — mudah di-mock!)
      │  single source of truth & mapping JSON ↔ Domain Model
      ▼
Service / Supabase Client (DB, RPC, Realtime, Storage, Edge Functions, LocalPrefs)
```

---

## 8. Dependensi & Paket Library

### Dipertahankan (Inti)
| Kategori | Paket | Kegunaan |
|----------|-------|----------|
| State & Routing | `flutter_riverpod`, `go_router` | State management, DI, & navigasi deklaratif |
| Backend & Network | `supabase_flutter`, `dio`, `flutter_dotenv` | BaaS client, HTTP client, env lokal |
| UI & Chart | `flex_color_scheme`, `fl_chart`, `flutter_slidable`, `skeletonizer`, `grouped_list`, `google_nav_bar`, `sign_in_button` | Theme M3, grafik, swipe list, shimmer loading |
| Media & Speech | `camera`, `image_picker`, `flutter_image_compress`, `permission_handler`, `speech_to_text` | Scan struk & input suara |
| Format & Export | `intl`, `flutter_multi_formatter`, `collection`, `uuid`, `csv`, `pdf`, `path_provider`, `share_plus` | Lokalisasi `id_ID`, export CSV/PDF |

### Disetujui untuk Ditambahkan di v4
- `shared_preferences` — persistensi `ThemeMode` & preferensi sembunyikan saldo.
- `mocktail` *(dev_dependency)* — mocking repository/service di unit test tanpa code generation.
- `package_info_plus` — menampilkan versi aplikasi dinamis di halaman Profil (tidak hardcoded `0.1.0`).

### Wajib Dihapus di P0 (Tidak Terpakai)
- `http`, `image`, `image_cropper` (+ `UCropActivity` di `AndroidManifest.xml`), `material_symbols_icons`, `path`, `riverpod`, `riverpod_annotation` (serta `build_runner` bila tidak dipakai).

---

## 9. Checklist Deliverables & Kriteria Penyerahan

### Wajib (Stabilisasi P0–P1)
- [ ] Seluruh dokumentasi (`AGENTS.md` + 7 dokumen di `docs/`) tersinkron dengan kode.
- [ ] `supabase/migrations/` memuat DDL 7 tabel eksisting, `wallet_transfers`, RLS policies, dan 5 RPC atomik.
- [ ] `supabase/functions/` aktif untuk `analyze-receipt` & `analyze-voice`; `GEMINI_API_KEY` dihapus dari APK.
- [ ] Polling 1 detik kategori dihapus & seluruh provider terhubung ke `currentUserIdProvider`.
- [ ] Seluruh bug kritis `T1.1`–`T1.6` diperbaiki dan tertutup oleh unit/widget test di `test/`.
- [ ] GitHub Actions CI menjalankan `flutter analyze` dan `flutter test` otomatis di setiap PR.

### Lanjutan (Rombak UI & Fitur Baru P2–P3)
- [ ] Struktur folder dimigrasikan ke `lib/core`, `lib/domain`, `lib/data`, `lib/ui/features`.
- [ ] `analytics_screen.dart` dipecah ≤ 400 LOC per file; `receipt_review` + `voice_input_review` disatukan.
- [ ] Design System v4 (`DuwitkuColors`, Theme Switcher) diterapkan di seluruh layar tanpa hardcoded color.
- [ ] AI Chat Assistant (`/chat_prompt`), Notifikasi/Reminder, Riwayat Transfer, dan Lupa Kata Sandi aktif penuh.
- [ ] Release config siap produksi (`applicationId` final, R8 minify, release signing, `RecognitionService` Android, `GIDClientID` iOS).

---

## 10. Konvensi Penamaan & Standar Kode

| Elemen | Konvensi | Contoh |
|--------|----------|--------|
| Class / Enum / Extension | `PascalCase` | `TransactionRepository`, `DuwitkuColors`, `SourceType` |
| Method / Variabel / Parameter | `camelCase` | `createTransactionAtomic`, `totalActiveAssets` |
| File & Folder Dart | `snake_case` | `transaction_batch_review_screen.dart`, `analytics_calculator.dart` |
| Riverpod Provider | suffix `Provider` | `currentUserIdProvider`, `homeSelectedMonthProvider` |
| Riverpod Notifier | suffix `Notifier` / `ViewModel` | `TransactionFilterNotifier`, `HomeViewModel` |
| File Migrasi SQL | `<timestamp>_<snake_case>.sql` | `202612300001_atomic_rpcs.sql` |
| Route `GoRouter` | lowercase `snake_case` / `kebab-case` konsisten | `/transaction_form`, `/batch_review`, `/wallet_detail` |
| Commit Message | Conventional Commits | `fix(tx): prevent double submit on transaction form` |
| Formatting & Lint | Wajib lolos sebelum PR | `dart format .` + `flutter analyze` (0 error/warning) |

---

## 11. Urutan Implementasi yang Direkomendasikan (Step-by-Step)

```text
Langkah 1:  Setup branch reengineer/v4, Supabase Staging, & ekspor schema ke supabase/migrations/ (Fase 0-1)
Langkah 2:  Verifikasi mekanisme update saldo duwitku-bot & terapkan 5 Postgres RPC + wallet_transfers (Fase 1)
Langkah 3:  Buat Supabase Edge Functions (analyze-receipt, analyze-voice) & hapus GEMINI_API_KEY dari APK (Fase 2)
Langkah 4:  Bersihkan 7 paket mati, hapus auth_screen.dart, perketat lint, & pasang GitHub Actions CI (Fase 2)
Langkah 5:  Bangun authStateProvider, currentUserIdProvider, constructor DI repo, & hapus polling kategori (Fase 3)
Langkah 6:  Perbaiki bug fungsional kritis T1.1 s/d T1.6 (Home, Form, Filter, Auth/Profile, Wallet/Budget, AI) (Fase 4)
Langkah 7:  Bangun automated test suite (test/domain, test/data, test/ui) hingga semua hijau (Fase 5)
Langkah 8:  Migrasi struktur folder ke core/domain/data/ui/features & StatefulShellRoute.indexedStack (Fase 6)
Langkah 9:  Pecah analytics_screen.dart & satukan TransactionBatchReviewScreen (Fase 6)
Langkah 10: Bangun Design System v4 (DuwitkuColors, shared widgets, ThemeMode persisten) (Fase 6)
Langkah 11: Rombak UI per fitur menggunakan Hot Reload di device lokal & aktifkan fitur baru P3 (Fase 7)
Langkah 12: Siapkan konfigurasi rilis Android/iOS, sinkronkan README.md, & audit akhir (Fase 8)
```

---

## 12. Tautan Dokumen Referensi Proyek

- [`docs/PRD.md`](docs/PRD.md) — Kebutuhan Produk, Scope v3 vs v4, dan Business Rules (`BR-01`..`BR-16`)
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Arsitektur As-Is/To-Be, ERD Aktual, Sequence Flows, dan `ADR-01`..`ADR-06`
- [`docs/USER_FLOW.md`](docs/USER_FLOW.md) — Peta Navigasi, Katalog Layar (`SCR-01`..`SCR-20`), dan Diagram `UF-01`..`UF-08`
- [`docs/USER_STORY.md`](docs/USER_STORY.md) — Backlog Epic (`EP-01`..`EP-07`), Story (`US-01`..`US-16`), dan Acceptance Criteria BDD
- [`docs/USER_GUIDE.md`](docs/USER_GUIDE.md) — Panduan Pengguna Akhir Ramah Non-Teknis
- [`docs/PROGRESS.md`](docs/PROGRESS.md) — Pelacak Progres Fase 0–8, Blocker, dan Log Aktivitas
- [`docs/AI_AGENT_PROMPT_GUIDE.md`](docs/AI_AGENT_PROMPT_GUIDE.md) — Kumpulan Prompt Audit & Eksekusi untuk AI Coding Agent
- [`README.md`](README.md) — Pengantar Publik & Panduan Instalasi Repositori
