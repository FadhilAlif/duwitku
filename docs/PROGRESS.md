# Project Progress Tracker — Duwitku v4.0 Re-Engineering
### Pelacak Progres End-to-End (Baseline v3.0.0 → Target v4.0)

| Metadata Pelaksanaan | Nilai |
|----------------------|-------|
| **Tanggal Mulai** | 2026-12-30 |
| **Target Selesai** | Bertahap (4 Prioritas: P0 → P1 → P2 → P3) |
| **Status Keseluruhan** | 🟡 In Progress |
| **Persentase Selesai** | ~95% (Fase 0–2 repo & CI selesai, Fase 3–7 selesai 100%, Fase 8 siap rilis di repo) |
| **PIC / Penanggung Jawab** | Fadhil Alif & AI Coding Agent |
| **Branch Target** | `reengineer/v4` (bercabang dari `development`) |

---

## Ringkasan Progress

| Fase | Prioritas | Komponen / Fokus Kerja | Status | Estimasi Waktu | Waktu Aktual | Env Utama |
|------|-----------|------------------------|--------|----------------|--------------|-----------|
| **0** | P0 | Audit End-to-End, Dokumentasi Re-Engineering, Setup Branch & Staging | 🟡 In Progress | 2–3 jam | ~1 jam | Remote + Local |
| **1** | P0 | Database Migrations, RLS & Atomic Postgres RPC (`wallet_transfers`) | 🟡 In Progress | 3–4 jam | ~1 jam | Remote + Supabase |
| **2** | P0 | Keamanan AI (Edge Functions), Cleanup Dependency & GitHub Actions CI | 🟡 In Progress | 3–4 jam | ~1 jam | Remote + Supabase |
| **3** | P0 | Core State Architecture (Auth-Aware Providers, DI Repo, Hapus Polling 1s) | 🟢 Selesai | 2–3 jam | ~1 jam | Remote |
| **4** | P1 | Bugfix Kritis Seluruh Fitur Eksisting (`T1.1`–`T1.6`) | 🟢 Selesai | 1–2 hari | ~1 jam | Remote + Local |
| **5** | P1 | Automated Testing Suite (`test/domain`, `test/data`, `test/ui`) | 🟢 Selesai | 1 hari | ~1 jam | Remote / CI |
| **6** | P2 | Refactor Feature-First, Pecah God Screens & Bangun Design System v4 | 🟢 Selesai | 2 hari | ~2 jam | Remote + Local |
| **7** | P2–P3 | Rombak UI End-to-End (Hot Reload) & Fitur Baru P3 | 🟢 Selesai | 3–5 hari | ~4 jam | **Local** + Remote |
| **8** | P3 | Release Readiness Android/iOS, Sync README & Final Audit | 🟡 In Progress | 1 hari | ~1 jam | Local |

> **Indikator Status**: 🔴 Belum Dimulai | 🟡 Sedang Berjalan (In Progress) | 🟢 Selesai (Completed) | ⚠️ Terkendala (Blocked)

---

## FASE 0 (P0) — Audit, Dokumentasi & Setup Lingkungan

**Status**: 🟡 In Progress

### Audit & Dokumentasi Fondasi
- [x] Audit end-to-end codebase v3.0.0 (69 file Dart, ~16.360 LOC, bug fungsional, keamanan, UI/UX, & schema drift).
- [x] Penyusunan blueprint arsitektur v4 dan daftar task prioritas P0–P3.
- [x] Pembuatan `AGENTS.md` (Hard Boundaries, kontrak RPC/Edge, skema aktual).
- [x] Pembuatan `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/USER_FLOW.md`, `docs/USER_STORY.md`, `docs/USER_GUIDE.md`, `docs/PROGRESS.md`, dan `docs/AI_AGENT_PROMPT_GUIDE.md`.

### Setup Branch & Lingkungan Pengembangan
- [x] Buat branch kerja `reengineer/v4` dari `development` (jangan menimpa `main` atau `development`).
- [ ] Clone repo ke local, siapkan `.env` lokal dari `.env.example`, dan verifikasi `flutter run` v3 berjalan di HP/Emulator.
- [ ] Siapkan project Supabase Staging terpisah agar data asli & `duwitku-bot` aman selama migrasi.
- [x] Audit isi repositori eksternal `duwitku-bot` (terkonfirmasi: `saveTransactions()` meng-update `wallets.initial_balance` manual — gunakan Postgres RPC tanpa DB trigger).
- [x] Evaluasi isi branch remote `origin/feat/notification` (`7e41a8f`: bug timezone UTC tanpa `flutter_timezone`, baru 1 jadwal statis, ada file log sampah — rebuild bersih di Fase 7).

---

## FASE 1 (P0) — Database Migrations, RLS & Atomic Postgres RPC

**Status**: 🟡 In Progress (Menunggu Eksekusi SQL di Supabase Staging / Production)

- [x] Ekspor / dokumentasikan skema aktual 7 tabel (`profiles`, `wallets`, `wallet_groups`, `wallet_group_members`, `categories`, `transactions`, `budgets`) & kebijakan RLS ke `supabase/migrations/202612300001_baseline_schema_and_rls.sql`.
- [x] Buat migrasi additive untuk tabel `wallet_transfers` beserta RLS policy (`BR-05`) di `supabase/migrations/202612300002_add_wallet_transfers.sql`.
- [x] Buat 5 PostgreSQL RPC atomik (`BR-04`, `BR-05`) di `supabase/migrations/202612300003_atomic_rpcs.sql`:
  - [x] `create_transaction_atomic`
  - [x] `update_transaction_atomic`
  - [x] `delete_transaction_atomic`
  - [x] `create_transactions_batch_atomic`
  - [x] `transfer_funds_atomic`
- [ ] Uji eksekusi seluruh migrasi & RPC pada Supabase Staging / Production (termasuk skenario saldo kurang & rollback). *(Panduan tersedia di `supabase/README.md`.)*
- [x] Perbarui `TransactionRepository` dan `WalletRepository` agar memanggil RPC (hapus read-modify-write Dart, tambah model `WalletTransfer`, `walletTransfersStreamProvider`, & field catatan di `TransferScreen`).

---

## FASE 2 (P0) — Keamanan AI (Edge Functions), Cleanup & CI

**Status**: 🟡 In Progress (Menunggu Deploy Edge Functions & Secret)

- [x] Implementasi Supabase Edge Functions (`BR-13`):
  - [x] `supabase/functions/analyze-receipt`
  - [x] `supabase/functions/analyze-voice`
  - [x] `supabase/functions/ai-chat` (kerangka / endpoint untuk P3)
- [ ] Set `GEMINI_API_KEY` di Supabase secrets & verifikasi autentikasi Bearer JWT. *(Panduan tersedia di `supabase/README.md`.)*
- [x] Hapus `GEMINI_API_KEY` dari `.env` client dan asset APK; ganti panggilan di `gemini_service.dart` & `receipt_service.dart` ke `AiProxyService`.
- [x] Hapus 7 paket tak terpakai di `pubspec.yaml` (`http`, `image`, `image_cropper`, `material_symbols_icons`, `path`, `riverpod`, `riverpod_annotation` + `build_runner` bila tak dipakai) serta sisa `UCropActivity` di `AndroidManifest.xml`.
- [x] Hapus dead code `lib/views/auth/auth_screen.dart`.
- [x] Perketat aturan lint di `analysis_options.yaml` dan buat `.github/workflows/ci.yml` (`flutter analyze` + `flutter test`).

---

## FASE 3 (P0) — Core State Architecture & Dependency Injection

**Status**: 🟢 Selesai

- [x] Buat `supabaseClientProvider`, `authStateProvider`, dan `currentUserIdProvider` di `lib/core/providers/`.
- [x] Sambungkan seluruh data provider ke `currentUserIdProvider` agar ganti akun/logout otomatis mereset state (`BR-16`).
- [x] Suntikkan `SupabaseClient` via constructor di seluruh repository (mudah di-mock).
- [x] Hapus pemanggilan `Supabase.instance.client` langsung dari 8 file view.
- [x] Hapus polling `Stream.periodic(1s)` pada `CategoryRepository` — ganti dengan `createRealtimeQueryStream` (Realtime listener + debounce).
- [x] Ubah query transaksi & anggaran agar terfilter di server (bukan full-table stream client-side) & selesaikan N+1 query di `WalletGroupRepository`.

---

## FASE 4 (P1) — Bugfix Kritis Fitur Eksisting (`T1.1`–`T1.6`)

**Status**: 🟢 Selesai

- [x] **T1.1 — Beranda (`SCR-06`)**: Pisahkan `homeSelectedMonthProvider` dari `transactionFilterProvider` (`BR-07`), chart 7 hari lintas bulan dengan label `Sen`/`Sel`/`Rab`, ubah *Transaksi Terkini* ke 5–10 transaksi terbaru, dan tampilkan error state.
- [x] **T1.2 — Form Transaksi (`SCR-13`)**: Tambah loading guard anti double-submit (`BR-11`), perbaiki ganti tipe saat Edit agar kategori tidak ditimpa balik, init dompet reaktif, format ribuan awal saat Edit, dan perbaiki `_formatDate` ("Hari Ini").
- [x] **T1.3 — Transaksi & Filter (`SCR-07`, `MOD-02`)**: Perbaiki `copyWith` agar `amountRange` bisa direset ke `null`, sinkronkan `TextEditingController` dengan `searchQueryProvider`, dan tangani error + rollback UI saat swipe-to-delete gagal.
- [x] **T1.4 — Auth, Profil & Parsing**: Ubah `InputPhoneScreen` ke `.upsert()`, normalisasi WA `08 → 628` di `EditProfileScreen` (`BR-10`), guard deleted default wallet, ganti `data.first` ke `firstOrNull`, dan beri fallback aman untuk `SourceType` (`BR-14`).
- [x] **T1.5 — Wallet & Budget**: Samakan rumus Total Aset (`is_active = true`, `BR-06`), buat `WalletDetailScreen` reaktif by `walletId`, perbaiki `daysRemaining` tanpa jam & overlap inklusif (`BR-15`), dan hentikan mutasi list di `build()`.
- [x] **T1.6 — AI Input (Kamera & Suara)**: Tambah cek `mounted` & enum status di `VoiceInputScreen`, balik urutan upload foto struk (analisis AI dulu baru upload / cleanup orphan `BR-13`), dan migrasikan `Navigator.push` ke `GoRouter`.

---

## FASE 5 (P1) — Automated Testing Suite

**Status**: 🟢 Selesai

- [x] Tambahkan `mocktail` di `dev_dependencies`.
- [x] Unit test domain (`test/domain/`): parsing `SourceType`, `PhoneNormalizer`, `WalletAssetsCalculator`, `BudgetProgressCalculator`, `AnalyticsCalculator`.
- [x] Unit test repository (`test/data/`): `TransactionRepository`, `WalletRepository`, `CategoryRepository`, `ProfileRepository`, `BudgetRepository` dengan mock `SupabaseClient`.
- [x] Widget test alur kritis (`test/ui/`): `TransactionFormScreen` (validasi & anti double-submit), `TransactionFilterSheet` (reset `amountRange`), dan guard navigasi Auth.
- [x] Seluruh `flutter test` lulus 100% di lokal & GitHub Actions CI.

---

## FASE 6 (P2) — Refactor Arsitektur & Design System v4

**Status**: 🟢 Selesai

- [x] Migrasikan struktur folder ke `lib/core`, `lib/domain`, `lib/data`, `lib/ui/core`, `lib/ui/features`.
- [x] Migrasikan `MainNavigationScreen` ke `GoRouter` `StatefulShellRoute.indexedStack` (hapus delay 2 detik di `SplashScreen`).
- [x] Pecah `analytics_screen.dart` (2.077 LOC) menjadi 7 file widget modular (≤ 400 LOC) + `AnalyticsCalculator`.
- [x] Satukan `receipt_review_screen.dart` (882 LOC) & `voice_input_review_screen.dart` (929 LOC) menjadi 1 `TransactionBatchReviewScreen`.
- [x] Bangun Design System v4: `AppTheme`, `DuwitkuColors` (`ThemeExtension` WCAG AA), `AppTypography`, `AppSpacing`, dan shared widgets (`DuwitkuCard`, `CurrencyText`, `MonthSelector`, `TransactionTile`, `AsyncStateView`).
- [x] Tambah persistensi `SharedPreferences` untuk `ThemeMode` dan toggle sembunyikan saldo.

---

## FASE 7 (P2–P3) — Rombak UI End-to-End (Local Hot Reload) & Fitur Baru

**Status**: 🟢 Selesai

### Rombak UI Bertahap per Fitur *(Kode UI selesai; direkomendasikan cek visual Hot Reload di HP/Emulator lokal)*
- [x] Bottom Navigation Bar & Quick Add Sheet (docked 5-slot `Beranda | Transaksi | (+) | Keuangan | Profil`, FAB tidak menutupi kartu konten).
- [x] Beranda (`SCR-06`) — Deep Emerald hero & Light/Dark Mode WCAG AA.
- [x] Transaksi, Filter Sheet & Form Transaksi (`SCR-07`, `MOD-02`, `SCR-13`).
- [x] Finance Hub: Analitik, Anggaran, Dompet, Detail, Transfer & Grup (`SCR-08`–`SCR-11`, `SCR-18`–`SCR-19`).
- [x] AI Input: Scan Struk, Pratinjau, Input Suara, Chat AI Placeholder & Unified Batch Review (`SCR-14`–`SCR-16`).
- [x] Auth, Onboarding, Profil & Kelola Kategori (`SCR-01`–`SCR-04`, `SCR-12`, `SCR-20`).

### Fitur Baru P3
- [x] Aktifkan **AI Financial Assistant** (`/chat_prompt`) via Edge Function `ai-chat` (mode **Asisten**, **Audit**, **Roasting** + konteks finansial bebas PII + **BYOK Gemini & Claude** terenkripsi via `flutter_secure_storage`).
- [x] Bangun ulang **Custom Multi-Schedule Notification Scheduler** buatan user (judul/pesan kustom, jam, hari berulang, toggle per jadwal, perbaikan `flutter_timezone` — tanpa merge kotor log dari `feat/notification`).
- [x] Tambah tampilan **Riwayat Transfer** (membaca tabel `wallet_transfers`).
- [x] Tambah opsi **Import CSV** untuk memindahkan riwayat transaksi eksternal (misal catatan Okt–Des dari aplikasi lain).
- [x] Tambah **Theme Switcher** (Light / Dark / System) di halaman Profil (terhubung ke `themeModeProvider` & persisten via `SharedPreferences`).
- [x] Tampilkan versi aplikasi dinamis di halaman Profil (`package_info_plus`).
- [x] Tambah **Lupa Kata Sandi** pada halaman Login.

---

## FASE 8 (P3) — Release Readiness & Final Audit

**Status**: 🟡 In Progress (Konfigurasi repo & dokumentasi selesai; menunggu rilis manual di perangkat lokal)

- [ ] Ganti `applicationId` dari `com.example.duwitku` ke ID produksi final *(dipertahankan selama dev/testing agar SHA-1 Google Sign-In lokal tetap cocok)*.
- [x] Aktifkan loader release signing keystore opsional (fallback ke debug bila `android/key.properties` belum ada, di-ignore Git) dan aktifkan R8 `isMinifyEnabled = true` + `isShrinkResources = true` + `proguard-rules.pro` bersih.
- [x] Tambah `<queries>` `android.speech.RecognitionService` & rapikan storage permission (`maxSdkVersion`) di `AndroidManifest.xml`.
- [x] Tambah template `GIDClientID` & `CFBundleURLTypes` di `ios/Runner/Info.plist` untuk Google Sign-In iOS.
- [x] Sinkronkan `README.md` (skema DB aktual, setup Edge Functions & BYOK) dan `docs/USER_GUIDE.md` (`v4.0.0`).
- [ ] Verifikasi `flutter build appbundle --release`, test E2E di perangkat fisik (Kamera, Mic, Google Sign-In, Export PDF/CSV), & merge PR ke `development`/`main`.

---

## Log Aktivitas

### 2026-12-30
- Selesai melakukan analisis end-to-end codebase Duwitku v3.0.0 (`lib/`, `pubspec.yaml`, `android/`, `ios/`, dan git history/branches).
- Menyusun blueprint arsitektur target v4.0 dan roadmap prioritas P0–P3.
- Membuat seluruh paket dokumentasi awal di repositori: `AGENTS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/USER_FLOW.md`, `docs/USER_STORY.md`, `docs/USER_GUIDE.md`, `docs/PROGRESS.md`, dan `docs/AI_AGENT_PROMPT_GUIDE.md`.
- Selesai mengaudit repositori publik `FadhilAlif/duwitku-bot` dan branch `origin/feat/notification` (`7e41a8f`); keputusan akhir: gunakan 5 Postgres RPC atomik tanpa DB trigger agar aman dari *double-deduct*.
- Branch `reengineer/v4` dibuat dari `development` dan paket dokumentasi di-push ke remote GitHub.
- Selesai Fase 1 sisi repo: `supabase/migrations/202612300001_baseline_schema_and_rls.sql`, `202612300002_add_wallet_transfers.sql`, `202612300003_atomic_rpcs.sql`, `supabase/README.md`, model `WalletTransfer`, integrasi 5 RPC atomik di `TransactionRepository` & `WalletRepository`, `walletTransfersStreamProvider`, serta field catatan di `TransferScreen`.

- Selesai Fase 2 sisi repo & CI: membuat 3 Supabase Edge Functions Gemini (`analyze-receipt`, `analyze-voice`, `ai-chat`) + helper `_shared/`, `AiProxyService`, memigrasikan `GeminiService` & `ReceiptService` (hapus `GEMINI_API_KEY` dari client `.env.example`), menghapus 7 paket mati + `build_runner` + `UCropActivity` + `auth_screen.dart`, memperketat `analysis_options.yaml`, menambah `.github/workflows/ci.yml`, dan unit test awal `test/models/wallet_transfer_test.dart` (5/5 lulus).
- Selesai Fase 3: membangun `supabase_realtime_stream.dart`, `AuthRepository`, `auth_provider.dart` (`supabaseClientProvider`, `authStateProvider`, `currentUserProvider`, `currentUserIdProvider`), DI constructor di seluruh repository, menghapus polling 1s `CategoryRepository`, filter server-side untuk transaksi & anggaran, perbaikan N+1 di `WalletGroupRepository`, menghubungkan seluruh provider ke `currentUserIdProvider` (`BR-16`), mengubah `router` ke `routerProvider`, menghapus seluruh `Supabase.instance` dari `lib/views/`, serta menghapus `auth_presenter.dart`.
- Selesai Fase 4 (`T1.1`–`T1.6`): memisahkan `homeSelectedMonthProvider` & `daily_summary_calculator` + daftar 10 transaksi terbaru & error state di Beranda (`BR-07`), memperbaiki Form Transaksi (loading guard `BR-11`, pilihan dompet aktif reaktif, kategori edit tidak ditimpa balik, format ribuan & `_formatDate`), memperbaiki filter `amountRange` reset + sinkronisasi pencarian + `TransactionListItem` bersama dengan rollback `DismissiblePane` & listener `DELETE` di `createRealtimeQueryStream`, menambah `PhoneNormalizer` (`BR-10`), `firstOrNull`/`maybeSingle` di `ProfileRepository`, sanitasi dompet default nonaktif/terhapus, fallback aman `SourceType` (`BR-14`), menyatukan rumus Total Aset lewat `WalletAssetsCalculator` (`BR-06`), membuat `WalletDetailScreen` reaktif, menambah `BudgetCalculator` (`BR-15`) & mencegah mutasi list di `build()`, membenahi `VoiceInputScreen` (enum status & guard `mounted`), membalik urutan OCR-sebelum-upload + pembersihan foto yatim (`BR-13`) di `ReceiptService`/`PreviewScreen`, memigrasikan `Navigator.push` scan struk ke `GoRouter` (`/scan_struk/preview`), serta menambah unit test `test/domain/fase4_bugfixes_test.dart` (total 16/16 lulus, 0 error/warning di `flutter analyze`).
- Selesai Fase 5: menambahkan `mocktail: ^1.0.4`, menaikkan `sign_in_button` ke `^5.0.0` (menarik `font_awesome_flutter` 11.0.0 yang kompatibel dengan `final class IconData` di Flutter 3.50), membuat kalkulator domain murni `BudgetProgressCalculator` dan `AnalyticsCalculator`, mock harness `test/helpers/mock_supabase.dart`, melengkapi unit test domain (`budget_progress_calculator_test.dart`, `analytics_calculator_test.dart`), 5 suite repository di `test/data/` (`transaction`, `wallet`, `category`, `profile`, `budget`), serta 3 widget test alur kritis di `test/ui/` (`transaction_form_screen_test.dart`, `transaction_filter_sheet_test.dart`, `auth_navigation_guard_test.dart`) — format check strict lolos (97 file), `flutter analyze --no-fatal-infos` exit 0 (0 error/warning), dan seluruh **64/64 test lulus**.
- Selesai Fase 6: memigrasikan struktur folder `lib/` ke arsitektur v4 Feature-First (`core/`, `data/`, `domain/`, `ui/core/`, `ui/features/`), memigrasikan navigasi utama ke `GoRouter` `StatefulShellRoute.indexedStack` (`MainShellScreen`) dengan `NoTransitionPage` pada `/` dan shell root (mencegah `Duplicate GlobalKey` saat redirect cepat) serta menghapus delay 2 detik di `SplashScreen` (`ADR-05`), memecah `analytics_screen.dart` (2.081 LOC) menjadi 10 file modular ≤ 236 LOC (`analytics_screen.dart`, `analytics_provider.dart`, 8 widget), menyatukan `receipt_review_screen.dart` + `voice_input_review_screen.dart` (1.813 LOC) menjadi `TransactionBatchReviewScreen` + 2 widget ≤ 326 LOC, membangun Design System v4 (`AppTheme`, `DuwitkuColors` WCAG AA, `AppTypography`, `AppSpacing`, serta 5 shared widgets), menambahkan `shared_preferences` + `LocalPrefsService` untuk persistensi `ThemeMode` & visibilitas saldo, memperbarui/menambah test (`local_prefs_service_test.dart`, `transaction_batch_review_screen_test.dart`, `auth_navigation_guard_test.dart`) — `dart format` strict lolos (120 file), `flutter analyze --no-fatal-infos` exit 0 (0 error/warning), dan seluruh **68/68 test lulus**.
- Selesai Fase 7 Rombak UI End-to-End (3 gelombang, inspirasi Finora × Olivo Deep Emerald): membundel font statis `PlusJakartaSans` (5 bobot + `OFL.txt`) & meningkatkan Design System v4.1 (`DuwitkuColors` dark charcoal elevation, `cardBorder`, `surfaceMuted`, `categoryColor`, `tabularFigures`); merombak **Wave 1** (`MainShellScreen` docked 5-slot dengan tombol `+` tengah & Quick Add 4 opsi, `HomeScreen` hero Deep Emerald + activity chart, `TransactionScreen`/Filter/Summary Strip/`TransactionFormScreen` modular); **Wave 2** (`FinanceHubScreen` pill segmented `TabBar`, `AnalyticsScreen` donut overview, `BudgetScreen` modular 4 file, seluruh suite `Wallet` + `TransferScreen` gaya Olivo + `finance_hub_and_transfer_test.dart`); **Wave 3** (`ProfileScreen` dengan `WhatsAppBotBanner`, Theme Switcher persisten `Sistem/Terang/Gelap`, switch `Sembunyikan Saldo`, `EditProfileScreen`, `ManageCategoriesScreen` modular + `CategoryFormSheet` dengan pemilih ikon & guard `BR-11`/`BR-09`, polesan `Login`/`Register`/`InputPhone`/`Splash`, dan tokenisasi penuh `VoiceInput`/`ScanStruk`/`Preview`/`ChatPrompt`/camera widgets + `profile_and_theme_switcher_test.dart`) — `ZERO_HARDCODED_ALL=OK`, `ZERO_SUPABASE_UI=OK`, seluruh file `lib/ui/features/` ≤ 380 LOC, `flutter analyze --no-fatal-infos` exit 0 (0 error/warning), dan seluruh **76/76 test lulus**.

### 2027-01-02
- **Backlog Wave A (`b322722`)**: Menambahkan **Riwayat Transfer** (`/transfer_history`), **Lupa Kata Sandi** (`ForgotPasswordSheet` + `resetPasswordForEmail`), dan versi aplikasi dinamis (`package_info_plus` + `appVersionProvider`), bump `version: 4.0.0+1`, serta `wave_a_p3_features_test.dart` (**80/80 test lulus**).
- **Backlog Wave B (`172477a`)**: Menambahkan **Custom Multi-Schedule Notification Scheduler** (`/notifications` dengan `flutter_local_notifications`, `flutter_timezone`, `timezone`, core library desugaring Android, & widget modular `notification_schedule_cards.dart`), **Import CSV Transaksi** (`/import_csv` dengan `file_picker`, `CsvTransactionImporter`, pemetaan kolom, dialog `PasteCsvDialog` dengan lifecycle controller aman, & widget modular `import_csv_preview_widgets.dart`), serta 3 suite test Wave B (**90/90 test lulus**).
- **Backlog Wave C + Fase 8**: Mengupgrade Edge Function `ai-chat` (persona `assistant`/`audit`/`roast` & `financial_context`), membangun **Asisten Keuangan AI** (`/chat_prompt`) lengkap dengan `FinancialContextBuilder` bebas PII, penyimpanan API key terenkripsi **BYOK Gemini & Claude** (`flutter_secure_storage`), provider `currentUserIdProvider`-scoped (`BR-16`), `AiChatBubble`, `AiProviderSettingsSheet`, pintasan 1-ketuk dari `HomeScreen` & Quick Add sheet, unit/widget test Wave C, konfigurasi Fase 8 (`AndroidManifest.xml`, `proguard-rules.pro`, `build.gradle.kts` R8 + optional `key.properties`, `.gitignore`, template iOS `Info.plist`), serta sinkronisasi `README.md`, `docs/USER_GUIDE.md`, dan `docs/PROGRESS.md`.

---

## Kendala & Blocker

| Tanggal | Komponen / Modul | Kendala / Hal yang Perlu Konfirmasi | Tindakan Resolusi | Status |
|---------|------------------|-------------------------------------|-------------------|--------|
| 2026-12-30 | `duwitku-bot` × DB RPC | `saveTransactions()` (`index.js:447–491`) meng-update `wallets.initial_balance` manual paralel dengan insert transaksi | Gunakan 5 Postgres RPC atomik **tanpa** DB trigger otomatis pada `transactions` untuk mencegah *double-deduct* | Teratasi |
| 2026-12-30 | Supabase Staging | Belum ada project Supabase staging terpisah untuk menguji migrasi SQL v4 | Buat project staging & jalankan `0001`–`0003` (atau `0002`–`0003` saja pada prod bila ingin additive) | Pending |
| 2026-12-30 | Branch `feat/notification` | Commit `7e41a8f` punya bug timezone UTC (tanpa `flutter_timezone`), baru 1 jadwal statis, & ada file log sampah (`build_log*.txt`, `problems-report.html`) | Jangan merge kotor; rebuild bersih dengan Multi-Schedule Custom Scheduler & `flutter_timezone` di Fase 7 | Teratasi |

---

## Keputusan Teknis yang Diambil

| Tanggal | Keputusan Teknis | Alasan & Rasionalisasi | Dampak terhadap Sistem |
|---------|------------------|------------------------|------------------------|
| 2026-12-30 | Workflow Hybrid (Local + Remote) | UI Flutter, kamera, mic, dan Google Sign-In wajib dites via Hot Reload di HP/Emulator lokal; refactor, test, & CI efisien di remote | Perubahan UI dikerjakan lokal, refactor & test bisa diakselerasi via remote PR |
| 2026-12-30 | Strategi Strangler Fig di branch `reengineer/v4` | Menjaga fitur lama tetap berfungsi & tidak menimpa `main`/`development` | Risiko regresi minimal dan rollback mudah |
| 2026-12-30 | Layered + Feature-First + Riverpod 3 (`ADR-01`) | Menghapus campuran MVP/MVC/direct Supabase agar konsisten dan testable | Semua repo pakai constructor DI |
| 2026-12-30 | Postgres RPC Atomik & skema additive (`ADR-02`) | Menghilangkan race condition saldo sambil menjaga kompatibilitas `duwitku-bot` | Zero breaking change pada tabel eksisting |
| 2026-12-30 | Supabase Edge Functions untuk Gemini (`ADR-03`) | Menghilangkan kebocoran `GEMINI_API_KEY` dari APK client | Wajib deploy Edge Function & Bearer JWT |
| 2026-12-30 | Design System `DuwitkuColors` WCAG AA (`ADR-06`) | Mengatasi 200+ hardcoded color dan kontras rendah di Dark Mode | Perombakan UI konsisten di seluruh layar |
