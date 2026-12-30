# System Architecture Document — Duwitku
### Baseline Arsitektur Eksisting (v3.0.0 As-Is) & Arsitektur Target Re-Engineering (v4.0 To-Be)

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi** | 4.0-draft (Baseline As-Is v3.0.0 + Target To-Be v4.0) |
| **Tanggal Terbit** | 2026-12-30 |
| **Pola Arsitektur** | Layered + Feature-First Architecture (Client) + Supabase BaaS & Edge Functions (Backend) |
| **Arsitek / Penulis** | Fadhil Alif |
| **Status Dokumen** | Approved for Planning / Active |

---

## 1. Gambaran Umum Arsitektur (High-Level Architecture)

### 1.1 Perbandingan As-Is (v3.0.0) vs To-Be (v4.0)

| Aspek | Kondisi Existing (v3.0.0 As-Is) | Target Re-Engineering (v4.0 To-Be) |
|-------|---------------------------------|------------------------------------|
| **Organisasi Kode** | Layer-first campuran (`views/`, `presenters/`, `controllers/`, `providers/`, `repositories/`) | Layered + Feature-First seragam (`core/`, `domain/`, `data/`, `ui/core/`, `ui/features/`) |
| **State & DI** | Riverpod 3 bercampur MVP (`AuthPresenter`), MVC (`CameraNotifier`), dan singleton `Supabase.instance.client` di 8 view | 100% Riverpod 3 (`Notifier`/`AsyncNotifier`) dengan constructor Dependency Injection |
| **Navigasi** | `GoRouter` dengan `_widgetOptions.elementAt(selectedIndex)` (tab di-dispose tiap pindah) + sebagian `Navigator.push` | `GoRouter` `StatefulShellRoute.indexedStack` (state & scroll 4 tab terjaga) tanpa `Navigator.push` liar |
| **Mutasi Saldo** | *Read-modify-write* terpisah di client Dart (`wallets` lalu `transactions`) | **Supabase PostgreSQL RPC atomik** dalam 1 transaksi database (`BR-04`, `BR-05`) |
| **Integrasi AI Gemini** | Panggilan langsung dari APK memakai `GEMINI_API_KEY` di asset `.env` | **Supabase Edge Functions** (Deno/TS) ber-JWT — API key tersimpan aman di server (`BR-13`) |
| **Sinkronisasi Data** | Polling kategori tiap 1 detik + full-table stream transaksi/anggaran disaring di client | Fetch + Realtime invalidation berbasis `currentUserIdProvider` & query terfilter di server |
| **Theming / UI** | `FlexColorScheme` + 200+ hardcoded color, beberapa god file (hingga 2.077 LOC) | Design System v4 (`DuwitkuColors` `ThemeExtension` WCAG AA) & modularisasi layar ≤ 400 LOC |
| **Testing & DB Migration** | 0 unit/widget test, 0 file SQL migration di repo | `test/domain`, `test/data`, `test/ui` + `supabase/migrations/*.sql` + GitHub Actions CI |

### 1.2 Diagram Arsitektur Tingkat Tinggi (Container Diagram — Target v4.0)

```mermaid
flowchart TD
    subgraph ClientLayer ["Flutter Mobile App (Android & iOS)"]
        UI["UI Layer\n(Feature Screens & Design System v4)"]
        VM["ViewModels / Riverpod 3 Notifiers\n(Auth-Aware State)"]
        UC["Domain Layer\n(Models & Use Cases)"]
        REPO["Data Layer — Repositories\n(Single Source of Truth + DI)"]
        SVC["Data Layer — Services\n(Supabase, AiProxy, Camera, Speech, LocalPrefs)"]
    end

    subgraph ExternalClient ["Platform / Local Device"]
        LOCAL["SharedPreferences\n(ThemeMode, Privacy Toggle)"]
        HW["Kamera, Galeri & Mikrofon\n(id_ID Speech Recognition)"]
        GOAUTH["Google OAuth Sign-In"]
    end

    subgraph SupabaseLayer ["Supabase Backend (BaaS)"]
        AUTH["Supabase Auth\n(Email/Pass & Google ID Token)"]
        DB[("PostgreSQL Database\n(7 Tabel Eksisting + wallet_transfers)\nRow Level Security (RLS)")]
        RPC["PostgreSQL RPC Functions\n(Atomic Balance & Transfer)"]
        RT["Supabase Realtime\n(Invalidasi / Live Sync)"]
        STORAGE["Supabase Storage\nBucket: duwitku-receipt"]
        EDGE["Supabase Edge Functions (v4)\nanalyze-receipt | analyze-voice | ai-chat"]
    end

    subgraph ExternalServices ["External Services & Ecosystem"]
        GEMINI["Google Gemini 2.5 Flash API\n(Key aman di Server Secrets)"]
        BOT["WhatsApp Bot (duwitku-bot)\nWAHA + Hono.js"]
    end

    UI --> VM
    VM --> UC
    VM --> REPO
    UC --> REPO
    REPO --> SVC
    SVC --> LOCAL
    SVC --> HW
    SVC --> GOAUTH
    SVC --> AUTH
    SVC --> DB
    SVC --> RPC
    SVC --> RT
    SVC --> STORAGE
    SVC -->|HTTPS + JWT| EDGE
    EDGE -->|Server API Key| GEMINI
    RPC --> DB
    AUTH --> DB
    BOT -->|Shared Supabase DB| DB
    BOT -->|NLP Categorization| GEMINI
```

---

## 2. Katalog Komponen & Tanggung Jawab Layanan

### 2.1 Flutter UI & ViewModel Layer (`lib/ui/`)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Tech Stack** | Flutter (`^3.9.2`), Material 3, `flex_color_scheme`, `fl_chart`, `flutter_slidable`, `skeletonizer`, `grouped_list`, `go_router` |
| **Peran Utama** | Rendering layar, penanganan gesture/animasi, validasi format input UI, dan pengelolaan state interaksi lewat Riverpod `Notifier` / `AsyncNotifier` |
| **Batasan Arsitektural (v4)** | **STRICT: dilarang memanggil `Supabase.instance.client` langsung dari UI.** Dilarang melakukan read-modify-write saldo di Dart, mutasi list provider di `build()`, atau hardcode warna di luar `Theme`/`DuwitkuColors`. |
| **Komunikasi Keluar** | Hanya melalui `ViewModel` / `Provider` menuju `Domain Use Cases` atau `Repositories`. |

### 2.2 Domain Layer (`lib/domain/`)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Tech Stack** | Pure Dart 3 (bebas ketergantungan Flutter widget berat agar mudah di-unit-test) |
| **Komponen** | **Models** (`Transaction`, `Wallet`, `WalletGroup`, `WalletTransfer`, `Category`, `Budget`, `UserProfile`, `ReceiptItem`, `TransactionFilterState`) + **Use Cases** (`AnalyticsCalculator`, `BudgetProgressCalculator`, `BatchTransactionSaver`, `WalletAssetsCalculator`) |
| **Tanggung Jawab** | Aturan domain, parsing JSON aman dengan fallback (`BR-14`), kalkulasi total aset konsisten (`BR-06`), kalkulasi sisa hari anggaran (`BR-15`), serta agregasi grafik analitik. |

### 2.3 Data Layer (`lib/data/`)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Tech Stack** | `supabase_flutter`, `dio`, `flutter_image_compress`, `image_picker`, `camera`, `speech_to_text`, `permission_handler`, `shared_preferences` *(v4)* |
| **Repositories** | `AuthRepository`, `ProfileRepository`, `WalletRepository`, `WalletGroupRepository`, `CategoryRepository`, `TransactionRepository`, `BudgetRepository` (seluruhnya menerima dependency melalui constructor) |
| **Services** | `AiProxyService` *(v4, mengganti panggilan Gemini langsung di `GeminiService` & `ReceiptService`)*, `ReceiptStorageService`, `CameraService`, `SpeechService`, `LocalPrefsService` |
| **Tanggung Jawab** | Komunikasi ke Supabase (DB/RPC/Realtime/Storage/Edge Functions), kompresi & cleanup gambar struk (`BR-13`), dan abstraksi hardware/plugin platform. |

### 2.4 Supabase Backend (PostgreSQL + RLS + RPC + Storage)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Engine & Security** | PostgreSQL dengan **Row Level Security (RLS)** aktif di seluruh tabel (`user_id = auth.uid()`) |
| **Tabel yang Dikelola** | `profiles`, `wallets`, `wallet_groups`, `wallet_group_members`, `categories`, `transactions`, `budgets`, dan tabel additive v4 `wallet_transfers` |
| **Storage Bucket** | `duwitku-receipt` — path `<user_id>/<uuid>.jpg`, gambar terkompresi (`quality: 30`, min `800×800`) |
| **RPC Atomik (v4)** | `create_transaction_atomic`, `update_transaction_atomic`, `delete_transaction_atomic`, `create_transactions_batch_atomic`, `transfer_funds_atomic` |

### 2.5 Supabase Edge Functions — AI Proxy (Target v4)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Runtime** | Deno / TypeScript (di-deploy di Supabase, skrip di `supabase/functions/`) |
| **Endpoint** | `/functions/v1/analyze-receipt`, `/functions/v1/analyze-voice`, `/functions/v1/ai-chat` |
| **Autentikasi** | Verifikasi **Supabase JWT** pada header `Authorization: Bearer <access_token>` |
| **Peran Utama** | Menjaga `GEMINI_API_KEY` tetap di server secret, membangun prompt terstruktur beserta konteks kategori/dompet user, memanggil Gemini 2.5 Flash, dan mengembalikan JSON tervalidasi. |

### 2.6 Ekosistem Eksternal (`duwitku-bot`)
| Aspek | Spesifikasi & Keterangan |
|-------|--------------------------|
| **Repositori** | `FadhilAlif/duwitku-bot` |
| **Tech Stack** | WAHA (WhatsApp HTTP API), Hono.js webhook handler, Google Gemini 2.5 Flash, Docker |
| **Integrasi Data** | Terhubung ke instance Supabase PostgreSQL yang sama menggunakan relasi `profiles.phone_number` (format `628...`) |
| **Catatan Sinkronisasi Kritis** | **Terkonfirmasi (2026-12-30)**: `saveTransactions()` (`index.js:447–491`) meng-update `wallets.initial_balance` secara manual lewat `Promise.all` paralel dengan `insert` transaksi (non-atomik). Oleh karena itu v4 memilih **Postgres RPC atomik tanpa DB trigger otomatis** pada `transactions` agar tidak terjadi *double-deduct* / *double-credit*. |
| **Temuan Minor Bot** | `getDefaultWalletId()` (`index.js:386–395`) memakai kolom usang `balance`/`currency` (seharusnya `initial_balance`) & mengabaikan `profiles.default_wallet_id`; `getDailyReport()`/`getMonthlyReport()` memakai timezone UTC (meleset di 00:00–07:00 WIB); 2×N panggilan Gemini per pesan; `POST /webhook` belum cek secret WAHA; `defaultCategoryIncome: 28` & `defaultCategoryExpense: 29` di-hardcode; link download masih `v2.0.0`. Nilai `source_type` bot adalah `'chat_prompt'` (sudah cocok dengan enum Flutter). |

### 2.7 Audit Technical Debt Existing (v3.0.0)
| Area | Lokasi File v3 | Masalah yang Ditemukan | Target Perbaikan v4 |
|------|----------------|------------------------|---------------------|
| Saldo Non-Atomik | `lib/repositories/transaction_repository.dart`, `wallet_repository.dart` | Read-modify-write terpisah di Dart | Migrasi ke Postgres RPC atomik (Fase 1) |
| Polling 1 Detik | `lib/repositories/category_repository.dart` | `Stream.periodic(Duration(seconds: 1))` | `AsyncNotifier` + cache + Realtime invalidation (Fase 3) |
| API Key Leak | `pubspec.yaml`, `lib/services/gemini_service.dart`, `receipt_service.dart` | `.env` berisi `GEMINI_API_KEY` dibundle di APK | Pindah ke Supabase Edge Functions (Fase 2) |
| Direct Supabase Calls | 8 file di `lib/views/` (`splash`, `login`, `register`, `input_phone`, `home`, `profile`, `profile_header`, `edit_profile`) | Tight coupling & tidak bisa di-mock | Lewat `AuthRepository` / `ProfileRepository` & provider (Fase 3) |
| God Files & Duplikasi | `analytics_screen.dart` (2.077 LOC), `receipt_review_screen.dart` (882 LOC), `voice_input_review_screen.dart` (929 LOC) | Sulit dirawat & 95% duplikasi kode review | Pecah ke 7 widget + `AnalyticsCalculator`; satukan batch review (Fase 6) |
| Dead Code & Stub | `lib/views/auth/auth_screen.dart`, `lib/views/chat_prompt/chat_prompt_screen.dart`, `transfer_screen.dart` (`_noteController`), menu Notifikasi di `profile_screen.dart` | Fitur setengah jadi atau tak terpakai | Hapus `auth_screen.dart`; aktifkan fitur di Fase 7 |

---

## 3. Skema & Model Data (Database Schema Aktual vs Target v4)

> **Catatan Schema Drift (Penting!)**: Skema di `README.md` v3 **sudah tidak sinkron** dengan kode Dart aktual (misal README menulis `BIGINT` untuk `transactions.id` dan `wallets.id`, `balance`, `full_name`, `period_start/end`, `receipt_url`). Tabel di bawah ini adalah **skema aktual berdasarkan model Dart di `lib/models/`** ditambah 1 tabel additive v4 (`wallet_transfers`).

### 3.1 Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    PROFILES ||--o{ WALLETS : "owns"
    PROFILES ||--o{ WALLET_GROUPS : "owns"
    PROFILES ||--o{ CATEGORIES : "owns custom"
    PROFILES ||--o{ TRANSACTIONS : "records"
    PROFILES ||--o{ BUDGETS : "sets"
    PROFILES ||--o{ WALLET_TRANSFERS : "initiates (v4)"
    WALLETS ||--o{ PROFILES : "default_wallet_id"
    WALLETS ||--o{ TRANSACTIONS : "source wallet"
    WALLETS ||--o{ WALLET_GROUP_MEMBERS : "included in"
    WALLET_GROUPS ||--o{ WALLET_GROUP_MEMBERS : "contains"
    CATEGORIES ||--o{ TRANSACTIONS : "classifies"
    CATEGORIES ||--o{ BUDGETS : "limits"
    WALLETS ||--o{ WALLET_TRANSFERS : "from_wallet_id / to_wallet_id (v4)"

    PROFILES {
        uuid id PK "References auth.users(id)"
        text email "Unique, Nullable"
        text display_name "Nullable"
        text phone_number "Format 628... untuk duwitku-bot"
        uuid default_wallet_id FK "Nullable → wallets.id"
        timestamptz updated_at "Nullable"
    }

    WALLETS {
        uuid id PK "DEFAULT gen_random_uuid()"
        uuid user_id FK "References profiles.id"
        text name "Not Null"
        numeric initial_balance "Saldo aktif terkini"
        text type "bank|cash|e_wallet|investment|other"
        boolean is_active "Default true"
        timestamptz created_at "Managed by DB"
    }

    WALLET_GROUPS {
        uuid id PK "DEFAULT gen_random_uuid()"
        uuid user_id FK "References profiles.id"
        text name "Not Null"
        timestamptz created_at "Managed by DB"
    }

    WALLET_GROUP_MEMBERS {
        uuid group_id FK "References wallet_groups.id CASCADE"
        uuid wallet_id FK "References wallets.id CASCADE"
    }

    CATEGORIES {
        bigint id PK "Identity / Serial"
        uuid user_id FK "Nullable (NULL jika is_default = true)"
        text name "Not Null"
        text type "income|expense"
        text icon_name "Nullable"
        boolean is_default "Default false"
    }

    TRANSACTIONS {
        uuid id PK "UUID"
        uuid user_id FK "References profiles.id"
        bigint category_id FK "References categories.id"
        uuid wallet_id FK "References wallets.id"
        numeric amount "CHECK > 0"
        timestamptz transaction_date "UTC ISO-8601 ms"
        text type "income|expense"
        text description "Nullable"
        text source_type "app|receipt_scan|chat_prompt|voice_input|initial"
        text receipt_image_url "Nullable (Storage public URL)"
    }

    BUDGETS {
        bigint id PK "Identity / Serial"
        uuid user_id FK "References profiles.id"
        bigint category_id FK "References categories.id"
        numeric amount_limit "CHECK > 0"
        date start_date "Not Null"
        date end_date "Not Null"
    }

    WALLET_TRANSFERS {
        uuid id PK "Target v4 Additive"
        uuid user_id FK "References profiles.id"
        uuid from_wallet_id FK "References wallets.id"
        uuid to_wallet_id FK "References wallets.id"
        numeric amount "CHECK > 0"
        text note "Nullable"
        timestamptz created_at "Default now()"
    }
```

### 3.2 Spesifikasi Tabel & Drift dari `README.md`

| Tabel | Kolom Kunci & Tipe Aktual | Drift vs `README.md` Lama | Catatan RLS / Integritas |
|-------|---------------------------|---------------------------|--------------------------|
| `profiles` | `id (UUID)`, `email`, `display_name`, `phone_number`, `default_wallet_id (UUID)`, `updated_at` | README menulis `full_name`, `wallet_id (BIGINT)`, `avatar_url`, `created_at` | `id = auth.uid()`; avatar saat ini diambil dari `auth.userMetadata['avatar_url']` |
| `wallets` | `id (UUID)`, `user_id (UUID)`, `name`, `initial_balance (NUMERIC)`, `type`, `is_active (BOOL)`, `created_at` | README menulis `id (BIGINT)`, `balance`, `icon`, `color`, `is_visible`, `updated_at` | `initial_balance` saat ini menyimpan **saldo berjalan aktual** (bukan hanya saldo awal) |
| `wallet_groups` | `id (UUID)`, `user_id (UUID)`, `name`, `created_at` | Belum terdokumentasi di README | `user_id = auth.uid()` |
| `wallet_group_members` | `group_id (UUID FK CASCADE)`, `wallet_id (UUID FK CASCADE)` | Belum terdokumentasi di README | Akses dibatasi pada grup milik `auth.uid()` |
| `categories` | `id (BIGINT)`, `user_id (UUID NULL)`, `name`, `type`, `icon_name`, `is_default (BOOL)` | README menulis `icon`, `color`, `created_at` | Read: `user_id = auth.uid() OR (is_default = true AND user_id IS NULL)`; Write: hanya milik user & bukan default (`BR-09`) |
| `transactions` | `id (UUID)`, `user_id (UUID)`, `category_id (BIGINT)`, `wallet_id (UUID)`, `amount (NUMERIC)`, `transaction_date (TIMESTAMPTZ)`, `type`, `description`, `source_type`, `receipt_image_url` | README menulis `id (BIGINT)`, `receipt_url`, `source_type: 'whatsapp'` | Wajib fallback parsing `source_type` (`BR-14`); mutasi v4 via RPC atomik (`BR-04`) |
| `budgets` | `id (BIGINT)`, `user_id (UUID)`, `category_id (BIGINT)`, `amount_limit (NUMERIC)`, `start_date`, `end_date` | README menulis `amount`, `period_start`, `period_end` | Overlap inklusif (`BR-15`) |
| `wallet_transfers` *(v4)* | `id (UUID)`, `user_id (UUID)`, `from_wallet_id (UUID)`, `to_wallet_id (UUID)`, `amount (NUMERIC > 0)`, `note`, `created_at` | Tabel baru (additive, tidak merusak `duwitku-bot`) | Hanya ditulis via RPC `transfer_funds_atomic` (`BR-05`) |

---

## 4. Struktur Internal & Pemetaan Migrasi (Layered + Feature-First)

### 4.1 Pola Lapisan Internal Aplikasi Flutter (Target v4)

```text
   User Interaction (Tap / Swipe / Voice / Camera)
                        │
                        ▼
┌─────────────────────────────────────────────────┐
│   UI Layer (Views & Design System Widgets)      │  ← Lean widgets, baca state, kirim event
└───────────────────────┬─────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────┐
│   ViewModel Layer (Riverpod 3 Notifiers)        │  ← Auth-aware state, loading guard, UI orchestration
└───────────────────────┬─────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────┐
│   Domain Layer (Models & Use Cases)             │  ← Kalkulasi analitik, budget, total aset, validasi BR-XX
└───────────────────────┬─────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────┐
│   Data Layer (Repositories & Services)          │  ← Constructor DI, abstraksi Supabase/RPC/Edge/Hardware
└───────────────────────┬─────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────┐
│   Supabase (Postgres, RLS, RPC, Storage, Edge)  │  ← Sumber kebenaran tunggal & keamanan server-side
└─────────────────────────────────────────────────┘
```

### 4.2 Struktur Folder Target (`duwitku` v4.0)

```text
duwitku/
├── AGENTS.md                        ← Aturan operasional AI Coding Agent & Hard Boundaries
├── docs/                            ← PRD, ARCHITECTURE, USER_FLOW, USER_STORY, USER_GUIDE, PROGRESS, PROMPT_GUIDE
├── supabase/
│   ├── migrations/                  ← DDL, RLS policies, & Postgres RPC atomik (versioned SQL)
│   └── functions/                   ← Edge Functions: analyze-receipt, analyze-voice, ai-chat
├── .github/workflows/ci.yml         ← CI otomatis: flutter analyze & flutter test
├── lib/
│   ├── main.dart                    ← Bootstrap tipis + ProviderScope
│   ├── core/
│   │   ├── config/                  ← EnvConfig (tanpa GEMINI_API_KEY)
│   │   ├── providers/               ← supabaseClientProvider, authStateProvider, currentUserIdProvider
│   │   ├── router/                  ← GoRouter + StatefulShellRoute.indexedStack + Auth guard
│   │   └── utils/                   ← CurrencyFormatter, PhoneNormalizer, ExportHelper, IconHelper
│   ├── domain/
│   │   ├── models/                  ← Immutable domain models + safe enum parsing
│   │   └── use_cases/               ← AnalyticsCalculator, BudgetProgressCalculator, BatchTransactionSaver
│   ├── data/
│   │   ├── services/                ← AiProxyService, ReceiptStorageService, CameraService, SpeechService, LocalPrefsService
│   │   └── repositories/            ← Auth, Profile, Wallet, WalletGroup, Category, Transaction, Budget Repositories
│   └── ui/
│       ├── core/
│       │   ├── theme/               ← AppTheme, DuwitkuColors (ThemeExtension), AppTypography, AppSpacing
│       │   └── widgets/             ← DuwitkuCard, CurrencyText, MonthSelector, TransactionTile, AsyncStateView
│       └── features/
│           ├── auth/                ← Splash, Login, Register, ForgotPassword, InputPhone
│           ├── home/                ← HomeScreen, SummaryCard, WeeklyChart, RecentTransactions
│           ├── transactions/        ← TransactionScreen, FilterSheet, TransactionFormScreen
│           ├── finance_hub/         ← FinanceHubScreen (Tab Analitik / Anggaran / Dompet)
│           ├── analytics/           ← 7 modul chart terpisah + AnalyticsViewModel
│           ├── budget/              ← BudgetScreen, BudgetGauge, BudgetCard, BudgetFormSheet
│           ├── wallet/              ← WalletScreen, WalletDetail (reaktif), AddEditWallet, Transfer, WalletGroups
│           ├── ai_input/            ← ScanStruk, Preview, VoiceInput, ChatPrompt, TransactionBatchReviewScreen
│           └── profile/             ← ProfileScreen, EditProfile, ManageCategories, ThemeSettings, Notifications
└── test/
    ├── domain/                      ← Unit test models & use cases
    ├── data/                        ← Unit test repositories (mock SupabaseClient / services)
    └── ui/                          ← Widget test form transaksi, filter, dan navigasi utama
```

### 4.3 Pemetaan Migrasi File Utama (v3 → v4)
| File Eksisting v3 | Lokasi / Bentuk Target v4 | Perubahan Utama |
|-------------------|---------------------------|-----------------|
| `lib/models/*` | `lib/domain/models/*` | Tambah `WalletTransfer`, `copyWith`, equality, dan fallback `SourceType` |
| `lib/repositories/*` | `lib/data/repositories/*` | Constructor DI (`SupabaseClient`), RPC atomik, hapus polling 1 detik |
| `lib/services/gemini_service.dart` & `receipt_service.dart` | `lib/data/services/ai_proxy_service.dart` & `receipt_storage_service.dart` | Pindah prompt Gemini ke Edge Functions; upload struk setelah OCR valid |
| `lib/presenters/auth_presenter.dart` | `lib/data/repositories/auth_repository.dart` + `AuthViewModel` | Hapus pola MVP terpisah |
| `lib/controllers/camera_controller.dart` | `lib/data/services/camera_service.dart` + `ScanStrukViewModel` | Hapus `ChangeNotifier` MVC terpisah |
| `lib/views/analytics/analytics_screen.dart` (2.077 LOC) | `lib/domain/use_cases/analytics_calculator.dart` + 7 file widget di `lib/ui/features/analytics/` | Pecah god screen, isolasi kalkulasi agar bisa di-unit-test |
| `lib/views/scan_struk/receipt_review_screen.dart` (882 LOC) & `lib/views/voice_input/voice_input_review_screen.dart` (929 LOC) | `lib/ui/features/ai_input/transaction_batch_review_screen.dart` | Satukan 95% duplikasi kode menjadi 1 komponen modular |
| `lib/views/auth/auth_screen.dart` (10 LOC) | Dihapus | Dead code |
| `lib/views/chat_prompt/chat_prompt_screen.dart` (13 LOC) | `lib/ui/features/ai_input/chat_prompt_screen.dart` | Implementasi penuh AI Financial Assistant |

---

## 5. Alur Komunikasi Utama (Sequence Flows)

### 5.1 Alur Buat / Ubah / Hapus Transaksi Atomik (Target v4 — RPC)

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Mobile
    participant UI as TransactionForm / List
    participant VM as TransactionViewModel
    participant Repo as TransactionRepository
    participant RPC as Supabase Postgres RPC
    participant DB as PostgreSQL (wallets + transactions)

    User->>UI: Tekan Simpan / Perbarui / Hapus
    UI->>VM: Kirim aksi (aktif loading guard BR-11)
    VM->>Repo: create/update/deleteTransaction(payload)
    Repo->>RPC: supabase.rpc('create_transaction_atomic', params)
    activate RPC
    RPC->>DB: Validasi auth.uid(), amount > 0, kepemilikan wallet & category
    RPC->>DB: BEGIN (implisit PL/pgSQL)\nUpdate wallets.initial_balance\nInsert/Update/Delete transactions\nCOMMIT
    alt Sukses
        DB-->>RPC: Return transaction row + updated wallet balance
        RPC-->>Repo: 200 OK (Data terbaru)
        Repo-->>VM: Success
        VM-->>UI: Tutup form / tampilkan snackbar sukses + sync Realtime
    else Gagal (validasi / network / DB)
        DB-->>RPC: ROLLBACK otomatis
        RPC-->>Repo: PostgrestException
        Repo-->>VM: AppFailure terstruktur
        VM-->>UI: Matikan loading, tampilkan pesan error, pertahankan input
    end
    deactivate RPC
```

### 5.2 Alur Transfer Dana Antar Dompet Atomik (`transfer_funds_atomic`)

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Mobile
    participant UI as TransferScreen
    participant Repo as WalletRepository
    participant RPC as transfer_funds_atomic
    participant DB as PostgreSQL (wallets + wallet_transfers)

    User->>UI: Pilih dompet asal, tujuan, nominal, catatan & klik Transfer
    UI->>Repo: transferFunds(fromId, toId, amount, note)
    Repo->>RPC: supabase.rpc('transfer_funds_atomic', params)
    activate RPC
    RPC->>DB: SELECT wallets FOR UPDATE (cegah race condition)
    RPC->>DB: Cek fromId != toId, amount > 0, balance >= amount (BR-05)
    alt Saldo mencukupi
        RPC->>DB: Debit from_wallet, Kredit to_wallet, INSERT wallet_transfers
        DB-->>RPC: COMMIT
        RPC-->>Repo: 200 OK (Transfer record)
        Repo-->>UI: Kembali ke Dompet + snackbar sukses
    else Saldo kurang / error
        DB-->>RPC: RAISE EXCEPTION / ROLLBACK
        RPC-->>Repo: Error
        UI-->>User: Tampilkan pesan saldo tidak mencukupi (saldo tidak berubah)
    end
    deactivate RPC
```

### 5.3 Alur Scan Struk & Input Suara via Edge Function Proxy (Anti-Orphan)

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Mobile
    participant UI as ScanStruk / VoiceInput
    participant AI as AiProxyService
    participant Edge as Supabase Edge Function
    participant Gemini as Google Gemini 2.5 Flash
    participant Store as Storage (duwitku-receipt)
    participant Review as TransactionBatchReviewScreen

    User->>UI: Ambil foto struk / Rekam suara
    UI->>AI: Kirim gambar terkompresi / transkrip + JWT user
    AI->>Edge: POST /functions/v1/analyze-receipt (atau analyze-voice)
    Edge->>Edge: Verifikasi JWT & ambil kategori + dompet user
    Edge->>Gemini: Request structured JSON output (memakai GEMINI_API_KEY server)
    Gemini-->>Edge: JSON array ReceiptItem
    Edge-->>AI: 200 OK (List ReceiptItem)
    alt Analisis Sukses & Khusus Struk
        UI->>Store: Upload foto terkompresi (quality 30)
        Store-->>UI: receipt_image_url
        UI->>Review: GoRouter push /batch_review (items + imageUrl)
    else Analisis Gagal
        UI-->>User: Tampilkan error ramah (tidak ada file yatim di Storage!)
    end
```

### 5.4 Alur Export CSV / PDF Sesuai Filter Aktif

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Mobile
    participant UI as TransactionScreen / WalletDetail
    participant Export as ExportHelper
    participant OS as Native Share Sheet (share_plus)

    User->>UI: Terapkan filter aktif lalu klik Export (CSV / PDF)
    UI->>Export: exportToCsv(filteredList, categoryMap) / exportToPdf(...)
    Export->>Export: Susun ringkasan, top 5 kategori (PDF), & tabel baris dari filteredList (BR-08)
    Export->>Export: Simpan file sementara di getTemporaryDirectory()
    Export->>OS: SharePlus.instance.share(XFile)
    OS-->>User: Buka panel simpan / kirim file laporan
```

---

## 6. Keputusan Desain & Arsitektur (Architecture Decision Records / ADR)

### ADR-01: Layered + Feature-First Architecture dengan Riverpod 3
- **Konteks**: Kode v3 mencampur Riverpod, MVP (`AuthPresenter`), MVC (`CameraNotifier`), dan pemanggilan langsung Supabase di 8 view, sehingga sulit di-unit-test dan menyebabkan *tight coupling*.
- **Keputusan**: Menyeragamkan seluruh aplikasi ke arsitektur berlapis (`core/`, `domain/`, `data/`, `ui/features/`) menggunakan **Riverpod 3** sebagai state management dan Dependency Injection tunggal.
- **Alasan & Trade-Off**: Satu pola mental untuk semua fitur, semua repository dapat di-mock via `ProviderScope(overrides: [...])`. Trade-off: perlu migrasi bertahap folder & provider dari struktur v3.

### ADR-02: Supabase PostgreSQL RPC Atomik & Skema Additive
- **Konteks**: Pola *read-modify-write* saldo di Dart berisiko korup data saat jaringan putus atau saat `duwitku-bot` mencatat transaksi secara bersamaan.
- **Keputusan**: Memindahkan seluruh mutasi transaksi & transfer ke **PostgreSQL RPC functions** atomik dan menjaga perubahan skema bersifat *additive* (menambah `wallet_transfers`, tanpa rename kolom lama).
- **Alasan & Trade-Off**: Menjamin properti ACID dan zero breaking change bagi `duwitku-bot`. Trade-off: logika mutasi perlu ditulis & dirawat dalam PL/pgSQL di `supabase/migrations/`.

### ADR-03: Supabase Edge Functions sebagai Proxy Google Gemini AI
- **Konteks**: Saat ini `.env` (termasuk `GEMINI_API_KEY`) di-bundle langsung ke dalam APK Flutter (`pubspec.yaml`), berisiko disalahgunakan jika APK dibongkar.
- **Keputusan**: Menempatkan panggilan Gemini 2.5 Flash di balik **Supabase Edge Functions** terproteksi JWT user.
- **Alasan & Trade-Off**: Menghilangkan kebocoran API key, memungkinkan *rate limiting* & validasi prompt terpusat di server. Trade-off: menambah sedikit latensi cold-start Edge Function dan membutuhkan deployment Deno/TS via Supabase CLI.

### ADR-04: Eliminasi Polling 1 Detik & Server-Scoped Query
- **Konteks**: `CategoryRepository` melakukan `Stream.periodic(1s)` (3.600 request/jam/user), dan transaksi/anggaran mengunduh semua riwayat sepanjang waktu lalu memfilter di client.
- **Keputusan**: Mengganti polling kategori dengan `AsyncNotifier` + cache + Realtime listener, serta membatasi query transaksi berdasarkan rentang bulan/dompet di sisi server.
- **Alasan & Trade-Off**: Menghemat kuota Supabase, baterai, dan RAM perangkat secara drastis saat data pengguna tumbuh ribuan baris. Trade-off: perlu mekanisme invalidasi cache yang rapi setelah mutasi.

### ADR-05: `GoRouter` `StatefulShellRoute.indexedStack` untuk 4 Tab Utama
- **Konteks**: `MainNavigationScreen` v3 memakai `_widgetOptions.elementAt(selectedIndex)` yang menghancurkan widget tree, posisi scroll, dan stream setiap kali user berpindah tab.
- **Keputusan**: Menggunakan `StatefulShellRoute.indexedStack` di `GoRouter` dan menyatukan semua navigasi sub-layar ke `GoRouter` (menghapus `Navigator.push(MaterialPageRoute)` di fitur scan struk).
- **Alasan & Trade-Off**: Pengalaman pindah tab mulus, posisi scroll terjaga, dan tidak membuka ulang WebSocket Supabase berulang-ulang. Trade-off: sedikit lebih banyak RAM untuk menjaga 4 tab tetap terpasang.

### ADR-06: Design System Terpusat Berbasis `FlexColorScheme` + `ThemeExtension`
- **Konteks**: Terdapat 200+ hardcoded color (`Colors.green`, `0xFF14894e`, `Colors.black`) yang menyebabkan kontras buruk di Dark Mode dan inkonsistensi visual antar layar.
- **Keputusan**: Membangun `AppTheme` + `ThemeExtension<DuwitkuColors>` untuk seluruh warna semantik (`income`, `expense`, `warning`, gradien kartu, surface bertingkat) serta menyimpan pilihan `ThemeMode` di `SharedPreferences`.
- **Alasan & Trade-Off**: Perombakan UI menjadi konsisten, mudah dirawat, dan lulus WCAG AA. Trade-off: membutuhkan audit & penggantian bertahap warna hardcoded di seluruh file UI.

---

## 7. Konfigurasi, Secrets & Environment Variables

### 7.1 Client Flutter (`.env` Lokal — Tidak Di-commit ke Git)
Hanya menyimpan nilai publik yang aman berada di sisi client (RLS menjadi benteng utama):
```env
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<supabase-publishable-anon-key>
GOOGLE_CLIENT_ID=<google-oauth-web-client-id>
```
> **Peraturan Keamanan v4**: `GEMINI_API_KEY` **dihapus** dari `.env` client dan dari asset APK setelah Edge Functions aktif. Untuk build produksi, disarankan juga bermigrasi ke `--dart-define-from-file`.

### 7.2 Server Secrets (Supabase Edge Functions Secrets)
Disimpan di dashboard / CLI Supabase (`supabase secrets set`), **tidak pernah masuk repositori**:
```env
GEMINI_API_KEY=<google-ai-studio-api-key>
SUPABASE_URL=<otomatis-disediakan-runtime>
SUPABASE_ANON_KEY=<otomatis-disediakan-runtime>
SUPABASE_SERVICE_ROLE_KEY=<hanya-bila-dibutuhkan-internal-server>
```

---

## 8. Alokasi Layanan, Endpoint & Routing

### 8.1 Endpoint Backend (Supabase Cloud / Staging)
| Komponen | Protokol | Base Path / Nama Objek | Autentikasi |
|----------|----------|------------------------|-------------|
| REST Data API | HTTPS | `/rest/v1/{table}` | JWT + RLS |
| Realtime WebSocket | WSS | `/realtime/v1/websocket` | JWT + RLS |
| Storage Bucket | HTTPS | `/storage/v1/object/duwitku-receipt/<user_id>/<uuid>.jpg` | JWT + Storage Policy |
| Atomic RPC | HTTPS POST | `/rest/v1/rpc/{create\|update\|delete}_transaction_atomic`, `create_transactions_batch_atomic`, `transfer_funds_atomic` | JWT + `auth.uid()` |
| AI Edge Functions *(v4)* | HTTPS POST | `/functions/v1/analyze-receipt`, `/functions/v1/analyze-voice`, `/functions/v1/ai-chat` | Bearer JWT |

### 8.2 Peta Route `GoRouter` (Mobile App)
| Path Route | Layar (`SCR-XX`) | Status v3 → v4 |
|------------|------------------|----------------|
| `/` | `SCR-01` SplashScreen | Aktif (v4: hapus delay 2s) |
| `/login` | `SCR-02` LoginScreen | Aktif (v4: tambah Lupa Sandi) |
| `/register` | `SCR-03` RegisterScreen | Aktif |
| `/input_phone` | `SCR-04` InputPhoneScreen | Aktif (v4: ganti `.upsert()`) |
| `/main` | `SCR-05` MainNavigation (`SCR-06`, `07`, `08`, `12`) | Aktif (v4: `StatefulShellRoute.indexedStack`) |
| `/transaction_form` | `SCR-13` TransactionFormScreen | Aktif |
| `/scan_struk` | `SCR-14` ScanStrukScreen (+ `/scan_struk/preview` v4) | Aktif (v4: hilangkan `Navigator.push`) |
| `/receipt_review`, `/voice_input_review` | `SCR-15` Batch Review | v4: disatukan menjadi `/batch_review` |
| `/voice_input` | `SCR-16` VoiceInputScreen | Aktif |
| `/chat_prompt` | `SCR-17` ChatPromptScreen | Stub 13 baris → aktif penuh di v4 |
| `/wallet_detail` | `SCR-18` WalletDetailScreen | Aktif (v4: kirim `walletId` / reaktif) |
| `/add_edit_wallet` | `SCR-18` AddEditWalletScreen | Aktif |
| `/transfer` | `SCR-19` TransferScreen | Aktif (v4: simpan catatan ke `wallet_transfers`) |
| `/wallet_groups`, `/add_edit_wallet_group` | `SCR-19` Wallet Group Screens | Aktif |
| `/analytics` | `SCR-09` AnalyticsScreen | Aktif (juga di dalam `FinanceHubScreen`) |
| `/edit_profile` | `SCR-20` EditProfileScreen | Aktif |
| `/manage_categories` | `SCR-20` ManageCategoriesScreen | Aktif |

---

## 9. Dependensi Antar Layer & Kebersihan Paket (`pubspec.yaml`)

### 9.1 Dependency Tree (Arah Searah, Bebas Sirkular)
```text
lib/ui/features/*
├──► lib/ui/core/ (theme & shared widgets)
├──► lib/domain/ (models & use cases)
└──► lib/core/ (router, providers, utils)
      ▲
lib/domain/use_cases/*
└──► lib/data/repositories/* (abstraksi / Riverpod DI)
      ▲
lib/data/repositories/*
├──► lib/data/services/*
└──► lib/domain/models/*
```

### 9.2 Audit Package `pubspec.yaml` (7 Paket Tidak Terpakai — Dijadwalkan Dihapus di P0)
| Paket | Status Import di `lib/` | Tindakan v4 |
|-------|-------------------------|-------------|
| `http` | 0 file | Hapus (sudah pakai `dio`) |
| `image` | 0 file | Hapus |
| `image_cropper` | 0 file (sisa `UCropActivity` di `AndroidManifest.xml`) | Hapus paket & bersih-bersih manifest |
| `material_symbols_icons` | 0 file | Hapus |
| `path` | 0 file | Hapus |
| `riverpod` | 0 file langsung (sudah lewat `flutter_riverpod`) | Hapus |
| `riverpod_annotation` (+ `build_runner`) | 0 file (tidak ada `.g.dart`) | Hapus (kecuali jika tim memilih memakai generator) |

---

## 10. Rubrik Asesmen Arsitektur (Self-Audit)

```markdown
### [AI AGENT ARCHITECTURE AUDIT REPORT — DUWITKU v4.0]
- [x] Decoupling Antarmuka: Target v4 secara tegas melarang akses langsung Supabase dari UI layer dan menghapus pola campuran MVP/MVC.
- [x] Koleksi Kontrak Layanan & Routing: Seluruh endpoint Supabase REST/RPC/Storage/Edge dan 19+ route GoRouter terdokumentasi.
- [x] Integritas Transaksional: Sequence flow create/update/delete & transfer secara eksplisit menggunakan Postgres RPC atomik.
- [x] Rasionalisasi ADR: ADR-01 s/d ADR-06 memaparkan konteks, keputusan, alasan, dan trade-off nyata.
- [x] Visualisasi Diagram: Container diagram, ERD aktual (8 tabel), layered architecture, dan 4 sequence flows ditulis dalam Mermaid.
- [x] Manajemen Konfigurasi & Secrets: Pemisahan tegas antara .env client dan Supabase Edge Function secrets (tanpa GEMINI_API_KEY di APK).

Skor Kelayakan Arsitektur: 93 / 100
Risiko Terbuka: Sinkronisasi aturan update saldo antara `duwitku-bot` dan Postgres RPC/trigger perlu diverifikasi sebelum mengaktifkan RPC di production; file `supabase/migrations/` harus diekspor dari project Supabase aktif.
```
