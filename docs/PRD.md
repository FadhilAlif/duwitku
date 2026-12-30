# Product Requirements Document (PRD) — Duwitku
### Baseline Aplikasi Eksisting (v3.0.0) & Spesifikasi Re-Engineering (v4.0)

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi** | 4.0-draft (Baseline v3.0.0 + Target Re-Engineering v4.0) |
| **Tanggal Terbit** | 2026-12-30 |
| **Status** | Active / Planning |
| **Penulis / Pemilik** | Fadhil Alif |
| **Repositori** | `FadhilAlif/duwitku` (ekosistem: `FadhilAlif/duwitku-bot`) |
| **Target Release** | Bertahap via branch `reengineer/v4` (Fase P0 → P3) |

---

## 1. Latar Belakang & Masalah Bisnis

### 1.1 Latar Belakang
**Duwitku** adalah aplikasi manajemen keuangan pribadi lintas platform berbasis **Flutter (Dart)** yang dirancang untuk membantu pengguna mencatat pemasukan dan pengeluaran, mengelola multi-dompet, merencanakan anggaran bulanan, menganalisis kebiasaan finansial, serta mencatat transaksi secara natural melalui **Scan Struk (OCR Gemini)**, **Input Suara (Speech-to-Text + Gemini)**, dan ekosistem **WhatsApp Bot (`duwitku-bot`)**.

Sebagai proyek mobile Flutter pertama yang sudah berjalan *end-to-end* hingga rilis tag `v3.0.0` (branch `development`, ~16.360 baris kode Dart di 69 file), audit teknis menyeluruh menemukan **6 masalah kritis** yang menghambat pengembangan fitur baru dan perombakan tampilan UI:

1. **Mutasi saldo tidak atomik (risiko korup data)**: Operasi tambah, ubah, hapus transaksi dan transfer dana masih menggunakan pola *read-modify-write* di sisi client Dart secara terpisah antara tabel `wallets` dan `transactions`. Jika koneksi terputus atau terjadi pencatatan bersamaan dengan `duwitku-bot`, saldo dompet bisa tidak sinkron atau uang transfer hilang.
2. **Kebocoran `GEMINI_API_KEY` di APK client**: File `.env` di-bundle sebagai Flutter asset di `pubspec.yaml` dan Gemini API dipanggil langsung dari perangkat pengguna sehingga API key mudah diekstrak dari file rilis APK.
3. **Polling kategori setiap 1 detik & full-table stream**: `CategoryRepository` menembak REST API Supabase setiap 1 detik (`Stream.periodic`) per pengguna (~3.600 request/jam), sementara transaksi dan anggaran mengunduh seluruh riwayat sepanjang masa ke RAM lalu menyaring di sisi client.
4. **Arsitektur campuran & God Files**: Repositori mencampur Riverpod, MVP (`auth_presenter.dart`), dan MVC (`camera_controller.dart`), panggilan langsung `Supabase.instance.client` tersebar di 8 file view, `analytics_screen.dart` mencapai 2.077 baris, serta `receipt_review_screen.dart` (882 baris) dan `voice_input_review_screen.dart` (929 baris) hampir 95% duplikat.
5. **Nol automated testing & schema drift**: Belum ada folder `test/` maupun skrip SQL migration di repositori. Skema database yang tertulis di `README.md` berbeda dengan model Dart aktual (`BIGINT` vs `UUID`, `balance` vs `initial_balance`, `full_name` vs `display_name`, dan sebagainya).
6. **Bug fungsional & masalah kontras UI/UX**: Filter halaman Transaksi bocor ke ringkasan Beranda, potensi *double-submit* pada form transaksi, inkonsistensi Total Aset antar layar, 200+ warna hardcoded yang merusak kontras di Dark Mode, serta tombol FAB `+` yang menimpa kartu konten.

### 1.2 Pendekatan Solusi
Re-engineering menuju **Duwitku v4.0** dilakukan dengan strategi **Strangler Fig (bertahap di branch `reengineer/v4`)** agar seluruh fitur lama tetap berfungsi tanpa regresi dan kompatibel penuh dengan `duwitku-bot`:

1. **Zero Breaking Change pada Database & Bot**: Seluruh perubahan skema database bersifat *additive* (menambah tabel `wallet_transfers` dan Postgres RPC atomik) tanpa mengganti nama atau menghapus kolom eksisting yang digunakan `duwitku-bot`.
2. **Keamanan & Integritas Data di Server**: Memindahkan panggilan Gemini ke **Supabase Edge Functions** ber-JWT dan memindahkan mutasi saldo ke **Supabase PostgreSQL RPC** atomik.
3. **Unifikasi Arsitektur & Safety Net Testing**: Menyeragamkan ke Layered + Feature-First Architecture (`core/`, `domain/`, `data/`, `ui/features/`) berbasis **Riverpod 3** dengan test suite untuk model, use case, repository, dan alur UI kritis.
4. **Design System v4 & Rombak UI Bertahap**: Membangun `ThemeExtension<DuwitkuColors>` dengan kontras WCAG AA (Light/Dark Mode) sebelum merombak layar satu per satu menggunakan *Hot Reload* di perangkat lokal.

---

## 2. Tujuan Produk & Indikator Keberhasilan

| Kode | Tujuan Produk (Goal) | Deskripsi | Indikator Keberhasilan (Success Metric / KPI) |
|------|----------------------|-----------|-----------------------------------------------|
| **G-01** | Pencatatan multi-modal cepat & akurat | Mendukung input transaksi manual, scan struk OCR, input suara, chat AI, dan WhatsApp Bot secara mulus | Waktu catat transaksi manual < 15 detik; 0 double-submit transaksi; 0 crash parsing `source_type` |
| **G-02** | Integritas saldo & transaksi atomik | Seluruh perubahan transaksi & transfer menjaga konsistensi saldo lintas multi-dompet dan grup dompet | 100% mutasi saldo melalui Postgres RPC atomik; 0 selisih rumus Total Aset antara Beranda & Dompet |
| **G-03** | Visibilitas keuangan real-time | Menyediakan ringkasan Beranda, anggaran bulanan, analitik visual, dan export CSV/PDF yang akurat | Filter Transaksi terisolasi dari Beranda; chart 7 hari akurat lintas bulan; export 100% sinkron filter aktif |
| **G-04** | Keamanan & kesiapan produksi | Menghilangkan kebocoran secret client, membenahi konfigurasi rilis Android/iOS, serta membangun CI & automated test | 0 `GEMINI_API_KEY` di APK; 0 polling periodik kategori; `flutter analyze` 0 error/warning; `flutter test` hijau di CI |
| **G-05** | UI/UX modern, konsisten & aksesibel | Merombak tampilan berbasis Design System v4 yang nyaman di Light Mode maupun Dark Mode | 0 hardcoded warna di layar v4; kontras teks lulus WCAG AA; 0 overlap FAB; tidak ada layar > 400 baris |
| **G-06** | Sinkronisasi penuh dengan `duwitku-bot` | Memastikan aplikasi mobile v4 dan bot WhatsApp bekerja harmonis pada basis data yang sama | 0 breaking change pada 7 tabel eksisting; normalisasi nomor WA `628...` konsisten di semua form profil |

---

## 3. Pengguna Target & Persona

| Kode Aktor | Role Pengguna | Deskripsi Tanggung Jawab | Kebutuhan Utama pada Sistem | Hak Akses |
|------------|---------------|--------------------------|-----------------------------|-----------|
| **ACT-01** | Pengguna Mobile (Personal Finance User) | Pengguna individu di Android/iOS yang mencatat, memantau anggaran, mengelola dompet, dan mengevaluasi pengeluaran harian/bulanan | Input cepat & multi-modal, privasi saldo, grafik jelas, UI nyaman di mode gelap/terang, export laporan | Full CRUD atas data sendiri (isolasi via Supabase RLS `user_id = auth.uid()`) |
| **ACT-02** | Pengguna WhatsApp Bot (`duwitku-bot`) | Pengguna `ACT-01` yang menghubungkan nomor WhatsApp (`628...`) agar dapat mencatat transaksi lewat chat bahasa natural (WAHA + Gemini) | Format nomor konsisten, kategori & dompet utama tersinkron, nilai `source_type` baru aman diparsing aplikasi mobile | Create & Read transaksi via layanan bot yang terhubung ke akun Supabase pengguna |

---

## 4. Ruang Lingkup Proyek (Scope)

### 4.1 Dalam Ruang Lingkup (In-Scope)

#### A. Fitur Existing v3 yang Dipertahankan & Ditingkatkan (Enhance + Bugfix)
- [ ] Autentikasi Email/Password & Google Sign-In (`SCR-02`, `SCR-03`) dengan guard router otomatis (`SCR-01`).
- [ ] Onboarding & pembaruan nomor WhatsApp (`SCR-04`, `SCR-20`) dengan perbaikan `.upsert()` dan normalisasi `08 → 628`.
- [ ] Beranda / Smart Dashboard (`SCR-06`) dengan isolasi filter dari halaman Transaksi, grafik 7 hari lintas bulan, dan daftar transaksi terkini yang informatif.
- [ ] Daftar, pencarian, filter multi-kriteria, swipe edit/hapus, dan export CSV/PDF (`SCR-07`, `MOD-02`).
- [ ] Form Tambah/Ubah Transaksi (`SCR-13`) dengan loading guard anti double-submit, perbaikan ganti tipe saat edit, dan init dompet reaktif.
- [ ] Multi-Wallet, Detail Dompet reaktif, Transfer Dana, dan Grup Dompet (`SCR-11`, `SCR-18`, `SCR-19`) dengan rumus Total Aset konsisten (`is_active = true`).
- [ ] Perencanaan Anggaran bulanan (`SCR-10`, `MOD-03`) dengan perbaikan `daysRemaining` kalender dan filter overlap tanggal inklusif.
- [ ] Analitik Keuangan (`SCR-09`) yang dipecah menjadi 7 komponen modular + `AnalyticsCalculator` yang teruji unit test.
- [ ] Pindai Struk kamera/galeri & Input Suara (`SCR-14`, `SCR-16`) dengan navigasi penuh `GoRouter`, pencegahan *orphan file*, dan penyatuan layar review batch (`SCR-15`).
- [ ] Manajemen Profil & Kategori kustom (`SCR-12`, `SCR-20`, `MOD-04`) tanpa polling 1 detik.

#### B. Penambahan & Perombakan Target v4 (New & Re-Engineering)
- [ ] Dokumentasi migrasi SQL & RLS di `supabase/migrations/` serta **Postgres RPC atomik** untuk transaksi & transfer.
- [ ] **Tabel additive `wallet_transfers`** untuk mencatat riwayat & catatan transfer antar dompet.
- [ ] **Supabase Edge Functions** sebagai proxy aman Google Gemini 2.5 Flash (`analyze-receipt`, `analyze-voice`, `ai-chat`).
- [ ] **AI Chat Financial Assistant** (`SCR-17` `/chat_prompt`) menggantikan layar stub v3.
- [ ] **Notifikasi & Reminder Kustom** — *User-Created Multi-Schedule Notification Scheduler* (judul/pesan kustom, jam, pengulangan harian/mingguan/bulanan, toggle aktif per jadwal, perbaikan `flutter_timezone`) menggantikan menu mati di Profil *(rebuild bersih dari konsep branch `feat/notification`)*.
- [ ] **Import CSV** *(opsional / P3)* untuk memindahkan catatan transaksi eksternal (misal riwayat Okt–Des dari aplikasi lain) ke Duwitku.
- [ ] **Lupa Kata Sandi (Forgot Password)** pada alur autentikasi.
- [ ] **Design System v4** (`AppTheme`, `DuwitkuColors`, Typography, Spacing, reusable widgets) + **Theme Switcher persisten** (Light / Dark / System).
- [ ] **Persistensi State Navigasi Utama** menggunakan `StatefulShellRoute.indexedStack` & penghapusan delay artifisial 2 detik di Splash Screen.
- [ ] **Pembersihan 7 dependency mati**, penghapusan `auth_screen.dart`, automated test suite (`test/`), GitHub Actions CI, dan kesiapan rilis Android/iOS (`applicationId`, R8, keystore, `RecognitionService`, `GIDClientID`).

### 4.2 Di Luar Ruang Lingkup (Out-of-Scope)
- ⛔ Integrasi mutasi rekening bank otomatis (*open banking* / scraping e-banking).
- ⛔ Payment gateway atau eksekusi transfer uang nyata antar bank/e-wallet.
- ⛔ Konversi multi-mata uang real-time (*live FX rates*); mata uang standar aplikasi adalah **IDR (Rupiah)**.
- ⛔ Ruang kerja kolaboratif multi-pengguna (*shared family/team budget*).
- ⛔ Rilis produksi aplikasi Web/Desktop (fokus utama v4 adalah Android & iOS).
- ⛔ Perubahan besar/rewrite pada repositori eksternal `duwitku-bot` di luar penyesuaian kompatibilitas saldo/payload.

---

## 5. Spesifikasi Fungsional

### 5.1 Autentikasi & Onboarding (`SCR-01` s/d `SCR-04`)

**Tujuan**: Mengelola akses aman pengguna ke akun Duwitku dan menghubungkan nomor WhatsApp untuk integrasi `duwitku-bot`.

#### A. Komponen & Field Utama
| Layar | Komponen / Field | Tipe | Wajib | Validasi & Perilaku |
|-------|------------------|------|-------|---------------------|
| `SCR-01` Splash | Logo & Auth Check | Auto Redirect | - | v3 menahan 2 detik; **v4**: cek sesi & `profiles.phone_number` tanpa delay artifisial |
| `SCR-02` Login | Email | Text Input | Ya | Format email valid (`RegExp`), disabled saat loading |
| `SCR-02` Login | Kata Sandi | Password Input | Ya | Min 6 karakter, obscure text, submit via keyboard |
| `SCR-02` Login | Tombol Google Sign-In | OAuth Button | Tidak | Menggunakan `google_sign_in` + `GOOGLE_CLIENT_ID` → `signInWithIdToken` Supabase |
| `SCR-02` Login | Lupa Kata Sandi *(v4)* | Text Button | Tidak | Memicu `resetPasswordForEmail` Supabase |
| `SCR-03` Register | Email, Sandi, Konfirmasi | Form Input | Ya | Sandi min 6 karakter; konfirmasi harus identik dengan sandi |
| `SCR-04` Input Phone | Nomor WhatsApp | Phone Input | Opsional (bisa Lewati) | Min 9 digit; dinormalisasi ke `628...`; disimpan via **`.upsert()`** (`BR-10`) |

---

### 5.2 Beranda / Smart Dashboard (`SCR-06`)

**Tujuan**: Memberikan ringkasan kesehatan keuangan bulan berjalan secara cepat tanpa terganggu oleh filter halaman Transaksi.

| Komponen UI | Sumber Data | Format / Perilaku Existing v3 → Target v4 |
|-------------|-------------|------------------------------------------|
| Selector Bulan | `homeSelectedMonthProvider` *(v4)* | **Perbaikan `BR-07`**: dipisah dari `transactionFilterProvider` agar filter Transaksi tidak mengubah angka Beranda |
| Kartu Ringkasan (*Summary Card*) | Transaksi bulan terpilih + bulan sebelumnya + `wallets` aktif | Menampilkan Total Pengeluaran, Pemasukan, Total Aset (`is_active = true`, `BR-06`), persentase perubahan pengeluaran MoM, dan toggle sembunyikan saldo (persisten lokal di v4) |
| Grafik Aktivitas 7 Hari | Transaksi 7 hari terakhir | **v4**: query lintas batas bulan agar tanggal 1–6 tidak bolong; label hari jelas (`Sen`, `Sel`, `Rab`, dst. — bukan 1 huruf `K J S M S S R`) |
| Daftar Transaksi Terkini | Transaksi terbaru | **v4**: menampilkan 5–10 transaksi terbaru (bukan hanya hari ini agar tidak sering kosong) + tautan "Lihat semua" ke Tab Transaksi |
| Loading & Error State | AsyncValue Riverpod | Menggunakan `Skeletonizer` saat loading dan state error + tombol Coba Lagi bila gagal |

---

### 5.3 Transaksi, Filter & Export CSV/PDF (`SCR-07`, `SCR-13`, `MOD-02`)

**Tujuan**: Mencatat, menelusuri, menyaring, mengubah, menghapus, dan mengekspor laporan transaksi pengguna.

#### A. Komponen Layar Daftar Transaksi (`SCR-07` & `MOD-02`)
| Komponen UI | Tipe Elemen | Fungsi & Perilaku |
|-------------|-------------|-------------------|
| Kolom Pencarian | Text Input | Filter *case-insensitive* pada `description` atau nama `category` (v4: tersinkron dengan `TextEditingController`) |
| Tombol Filter (`MOD-02`) | Modal Bottom Sheet | Filter rentang tanggal, tipe (`income`/`expense`), multi-kategori, rentang nominal (`RangeSlider`), dan tombol Reset (v4: reset `amountRange` ke `null`) |
| Daftar Transaksi | Grouped List (by tanggal DESC) | Header tanggal sticky, ikon kategori, nama dompet, badge sumber (`app`, `receipt_scan`, `voice_input`, `chat_prompt`, `whatsapp`), nominal berwarna semantik |
| Aksi Swipe Kiri / Kanan | `Slidable` | **Ubah** → `SCR-13` (mode Edit); **Hapus** → dialog konfirmasi `MOD-05` + tampilkan error & rollback UI jika gagal |
| Tombol Export | PopupMenu (`CSV` / `PDF`) | Menjalankan `ExportHelper` hanya pada daftar transaksi hasil filter aktif (`BR-08`) lalu membagikan via `share_plus` |

#### B. Form Input Transaksi — Mode Create & Edit (`SCR-13`)
| Nama Field | Tipe Input | Wajib | Aturan Validasi | Default / Sumber Opsi |
|------------|------------|-------|-----------------|-----------------------|
| Tipe Transaksi | `SegmentedButton` | Ya | `expense` atau `income` | `expense` (mode Create); v4: ganti tipe saat Edit mereset kategori tanpa ditimpa ulang |
| Nominal (`amount`) | Number + Currency Formatter | Ya | Numerik, **`> 0`** (`BR-02`), pemisah ribuan titik | Kosong (Create) / terformat ribuan (Edit) |
| Dompet (`wallet_id`) | Dropdown | Ya | Dompet valid & aktif milik user (`BR-03`) | Reaktif dari `profile.defaultWalletId` atau dompet aktif pertama |
| Kategori (`category_id`) | Chip Grid (`Wrap`) | Ya | Kategori sesuai tipe transaksi (`BR-03`) | Pilihan kategori user + bawaan (`categories`) |
| Tanggal & Waktu | DatePicker + TimePicker | Ya | Valid timestamp lokal → dikonversi UTC ms | Hari ini & jam sekarang (perbaikan `_formatDate` bandingkan tanggal tanpa jam) |
| Deskripsi | Text Input | Tidak | Opsional, trim whitespace | Kosong |
| Tombol Simpan / Perbarui | Primary `FilledButton` | Ya | Loading guard anti double-submit (`BR-11`) | Eksekusi Postgres RPC atomik (`BR-04`) |

---

### 5.4 Multi-Wallet, Transfer & Grup Dompet (`SCR-11`, `SCR-18`, `SCR-19`)

**Tujuan**: Mengelola beberapa sumber dana (Bank, Tunai, E-Wallet, Investasi, Lainnya), transfer antar dompet, dan pengelompokan portofolio.

| Modul / Layar | Fitur & Validasi Utama | Perbaikan Target v4 |
|---------------|------------------------|---------------------|
| Daftar Dompet (`SCR-11`) | Kartu Total Aset, toggle privasi saldo, tombol Transfer (aktif bila dompet ≥ 2), tombol Grup Dompet, daftar dompet + aksi swipe | Samakan rumus Total Aset hanya untuk `is_active = true` (`BR-06`) agar identik dengan Beranda |
| Form Dompet (`SCR-18`) | Nama dompet (wajib), tipe (`bank`, `cash`, `e_wallet`, `investment`, `other`), saldo (`initial_balance`), status aktif | Validasi loading guard, feedback error ramah pengguna |
| Detail Dompet (`SCR-18`) | Ringkasan saldo dompet, daftar transaksi khusus dompet tersebut, tombol export CSV/PDF | Terima `walletId` (reaktif ke stream dompet, bukan snapshot statis `Wallet`) agar saldo ikut berubah saat transaksi dihapus/diubah |
| Transfer Dana (`SCR-19`) | Pilih dompet asal ≠ tujuan, nominal `> 0`, saldo asal mencukupi, tombol tukar (*swap*), input catatan | Eksekusi atomik via RPC `transfer_funds_atomic` + simpan riwayat & catatan ke tabel `wallet_transfers` (`BR-05`) |
| Grup Dompet (`SCR-19`) | Buat/ubah/hapus grup & pilih beberapa dompet anggota, hitung total saldo per grup | Ganti query N+1 menjadi query terintegrasi / Realtime listener pada `wallet_group_members` |

---

### 5.5 Perencanaan Anggaran Bulanan (`SCR-10`, `MOD-03`)

**Tujuan**: Membantu pengguna menetapkan batas pengeluaran per kategori per bulan dan memantau pemakaian secara visual.

- **Komponen UI**: Selector bulan, badge sisa hari bulan berjalan, kartu gauge total anggaran (*terpakai vs batas*), daftar kartu anggaran per kategori dengan progress bar warna semantik (aman/peringatan/melebihi batas), dan bottom sheet form Tambah/Ubah/Hapus (`MOD-03`).
- **Perbaikan v4**:
  - `daysRemaining` dihitung berdasarkan selisih tanggal kalender tanpa jam (`DateTime(y, m, d)`) sehingga tidak meleset 1 hari (`BR-15`).
  - Filter overlap anggaran menggunakan perbandingan inklusif (`start_date <= month_end AND end_date >= month_start`) (`BR-15`).
  - Dilarang memutasi list provider dengan `.sort()` langsung di dalam `build()`.
  - Validasi nominal batas `> 0`, loading guard saat simpan/hapus (`BR-11`), dan konfirmasi hapus dinamis (`BR-12`).

---

### 5.6 Visual Analytics (`SCR-09`)

**Tujuan**: Menyajikan pola pemasukan dan pengeluaran yang mendalam dengan filter bulan dan granularitas harian/mingguan.

**7 Modul Visualisasi** (di v4 dipecah dari `analytics_screen.dart` 2.077 baris menjadi komponen terpisah + `AnalyticsCalculator`):
1. `TotalSpendingCard` — Ringkasan total pengeluaran, pemasukan, dan arus kas bersih bulan terpilih.
2. `IncomeExpenseBarChart` — Grafik batang perbandingan pemasukan & pengeluaran dalam mode **Harian** atau **Mingguan** (`fl_chart`).
3. `SmartOverviewPieChart` — Diagram donut & daftar persentase pengeluaran per kategori.
4. `TopTransactionsSection` — Daftar transaksi pengeluaran/pemasukan terbesar.
5. `DailyAverageCard` — Rata-rata pengeluaran & pemasukan harian.
6. `MonthComparisonCard` — Perbandingan bulan terpilih dengan bulan sebelumnya.
7. `ExpenseFreeDaysCard` — Jumlah hari tanpa pengeluaran (*no-spend days*).

---

### 5.7 AI Multi-Modal Input (`SCR-14` s/d `SCR-17`) & Profil/Kategori (`SCR-12`, `SCR-20`)

| Modul | Perilaku & Spesifikasi | Peningkatan Target v4 |
|-------|------------------------|-----------------------|
| Pindai Struk (`SCR-14`) | Akses kamera (flash, switch lens, lifecycle pause/resume, permission handling) atau pilih dari galeri → Pratinjau foto | Navigasi 100% `GoRouter`; panggil Edge Function `analyze-receipt`; kompres & upload foto ke bucket `duwitku-receipt` **hanya setelah analisis sukses** / hapus bila gagal (`BR-13`) |
| Input Suara (`SCR-16`) | Speech-to-text lokal (`id_ID`, partial results, timeout) → kirim transkrip ke AI | Gunakan enum status eksplisit (bukan teks placeholder); wajib cek `mounted` di callback speech; panggil Edge Function `analyze-voice` |
| Unified Batch Review (`SCR-15`) | Review daftar item hasil OCR/Suara, tambah/hapus item, ubah nominal/kategori/tipe, pilih dompet/tanggal/waktu, simpan massal | Gabung `receipt_review_screen.dart` & `voice_input_review_screen.dart` menjadi 1 `TransactionBatchReviewScreen`; simpan via `create_transactions_batch_atomic` |
| AI Chat Assistant (`SCR-17`) | Layar `/chat_prompt` *(v3 masih stub 13 baris)* | Aktifkan percakapan keuangan natural via Edge Function `ai-chat` (tanya ringkasan & catat transaksi cepat) |
| Profil & Kategori (`SCR-12`, `SCR-20`, `MOD-04`) | Avatar, nama, email (read-only), nomor WA, default wallet, CRUD kategori kustom (kategori bawaan read-only `BR-09`), logout (`MOD-06`) | Tambah normalisasi nomor WA `08 → 628` di Edit Profile, guard bila default wallet sudah dihapus, **Theme Switcher** (Light/Dark/System), dan aktifkan menu **Notifikasi** |

---

### 5.8 Aturan Bisnis Utama (Business Rules)

| Kode Rule | Pernyataan Aturan Bisnis (Rule Statement) | Lapisan Penegakan (Enforcement Layer) | Penanganan Jika Melanggar (Error Response / Perilaku) |
|-----------|------------------------------------------|---------------------------------------|-------------------------------------------------------|
| **BR-01** | Isolasi data per pengguna via Supabase RLS (`user_id = auth.uid()`), kecuali kategori bawaan (`is_default = true AND user_id IS NULL`) | Supabase PostgreSQL RLS | Query/mutasi lintas akun ditolak server (0 baris / HTTP 403) |
| **BR-02** | Nominal transaksi (`amount`) dan transfer wajib bernilai `> 0`; nilai `0` atau negatif ditolak | Form UI + Postgres RPC / CHECK constraint | Validasi inline `"Jumlah harus lebih dari 0"` / Exception RPC |
| **BR-03** | Setiap transaksi wajib memiliki `category_id` yang sesuai `type` (`income`/`expense`) dan `wallet_id` aktif milik pengguna | Form UI + Postgres RPC | Validasi snackbar/inline & penolakan transaksi di RPC |
| **BR-04** | Mutasi transaksi (`create`/`update`/`delete`/batch) wajib memperbarui saldo dompet secara atomik dalam 1 transaksi DB | Supabase Postgres RPC (`BEGIN ... COMMIT` implisit PL/pgSQL) | Rollback otomatis seluruh perubahan jika ada langkah gagal |
| **BR-05** | Transfer antar dompet wajib `from_wallet_id != to_wallet_id`, `amount > 0`, saldo dompet asal mencukupi, atomik di server, dan tercatat di `wallet_transfers` *(v4)* | Form UI + RPC `transfer_funds_atomic` | Pesan `"Saldo dompet tidak mencukupi"` / rollback jika gagal |
| **BR-06** | Total Aset di seluruh layar (Beranda & Dompet) wajib menggunakan rumus `SUM(wallets.initial_balance)` untuk `is_active = true` | Domain Helper / Provider terpusat | Konsistensi 100% angka Total Aset lintas tab |
| **BR-07** | Filter pada layar Transaksi (kategori, nominal, tipe, pencarian) tidak boleh memengaruhi kalkulasi Beranda | Riverpod Provider (`homeSelectedMonthProvider` terpisah) | Mengubah filter Transaksi tidak mengubah metrik Beranda |
| **BR-08** | Export CSV/PDF hanya memproses daftar transaksi sesuai filter aktif (atau dompet aktif di Detail Dompet) | `ExportHelper` menerima list aktif terfilter | Output file selalu sinkron dengan layar saat tombol ditekan |
| **BR-09** | Kategori bawaan (`is_default = true`) bersifat read-only — tidak boleh diubah atau dihapus | UI (sembunyikan aksi) + Repository + RLS | Exception `"Tidak dapat mengubah/menghapus kategori bawaan"` |
| **BR-10** | Nomor WhatsApp wajib dinormalisasi ke format `628xxxxxxxxx` di `InputPhoneScreen` dan `EditProfileScreen`; penyimpanan profil awal wajib `.upsert()` | `PhoneNormalizer` + `ProfileRepository` | Profil belum ada tetap tersimpan; link `duwitku-bot` tidak putus |
| **BR-11** | Pencegahan double-submit: seluruh aksi simpan, transfer, dan hapus wajib menonaktifkan kontrol & menampilkan loading | View / ViewModel state (`isSubmitting`) | Klik berulang diabaikan sampai request pertama selesai |
| **BR-12** | Penghapusan transaksi, dompet, grup dompet, anggaran, dan kategori wajib melalui dialog konfirmasi eksplisit menyebut nama/deskripsi item | UI Modal (`MOD-05`) | Tidak ada penghapusan sebelum user menekan konfirmasi "Hapus" |
| **BR-13** | `GEMINI_API_KEY` dilarang dibundle di client APK; foto struk hanya diupload setelah analisis sukses atau dihapus bila analisis gagal | Supabase Edge Functions + `ReceiptService` | HTTP 401 tanpa JWT valid; 0 *orphan file* di `duwitku-receipt` |
| **BR-14** | Parsing `source_type` wajib memiliki fallback aman agar nilai asing dari `duwitku-bot` (misal `'whatsapp'`) tidak membuat stream crash | Domain Model (`Transaction.fromJson`) | Fallback aman tanpa melempar uncaught `Exception` |
| **BR-15** | Filter overlap anggaran bersifat inklusif (`start_date <= month_end AND end_date >= month_start`) dan `daysRemaining` tanpa komponen jam | `BudgetRepository` + `BudgetCalculator` | Tidak ada anggaran yang terlewat di batas tanggal; sisa hari akurat |
| **BR-16** | Logout / ganti akun wajib mereset seluruh provider, cache, dan stream aktif berbasis `currentUserIdProvider` | Riverpod Provider Graph | Zero kebocoran data atau polling sisa akun sebelumnya |

---

## 6. Spesifikasi Non-Fungsional (NFR)

| Dimensi | Parameter | Spesifikasi / Target |
|---------|-----------|----------------------|
| **Framework Mobile** | Flutter & Dart | Flutter SDK stabil (`^3.9.2`), Dart 3 (null-safety ketat), Material 3 |
| **State & Routing** | Package Inti | `flutter_riverpod` v3.x, `go_router` v17.x (`StatefulShellRoute.indexedStack`) |
| **Backend & Database** | BaaS | Supabase (PostgreSQL + RLS + Realtime + Storage + Edge Functions Deno/TS) |
| **AI & Speech** | Integrasi | Google Gemini 2.5 Flash (via Edge Function di v4), `speech_to_text` (`id_ID`) |
| **Performa** | Efisiensi Jaringan & Startup | 0 polling 1 detik; query transaksi dibatasi bulan/dompet; cold start tanpa delay artifisial 2 detik |
| **Keamanan** | Secrets & Auth | Hanya `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_CLIENT_ID` di client; RLS aktif di semua tabel; Edge Function wajib verifikasi JWT |
| **Aksesibilitas & UI** | Contrast & Layout | Kontras teks memenuhi WCAG AA pada Light & Dark Mode; bebas `RenderFlex overflow` di layar 360dp s/d tablet |
| **Kualitas Kode & Testing** | Static Analysis & Test | `flutter analyze` 0 error/warning; cakupan unit test untuk model, kalkulator domain, dan repository; layar v4 ≤ 400 baris |
| **Kompatibilitas OS** | Platform Target | Android (minSdk Flutter default, dukungan `<queries>` speech Android 11+) & iOS (permission kamera/galeri/mikrofon/speech + `GIDClientID`) |

---

## 7. Ketentuan Deliverables & Struktur Penyerahan

| Item Deliverable | Format / Path | Status Wajib |
|------------------|---------------|--------------|
| Source Code Flutter v4 | Repositori `FadhilAlif/duwitku` (branch `reengineer/v4`) | **Wajib** |
| Paket Dokumentasi Lengkap | `AGENTS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/USER_FLOW.md`, `docs/USER_STORY.md`, `docs/USER_GUIDE.md`, `docs/PROGRESS.md`, `docs/AI_AGENT_PROMPT_GUIDE.md` | **Wajib** |
| Skrip Migrasi DB & RPC | `supabase/migrations/*.sql` (7 tabel aktual + `wallet_transfers` + RPC atomik + RLS) | **Wajib** |
| Supabase Edge Functions | `supabase/functions/analyze-receipt`, `analyze-voice`, `ai-chat` | **Wajib (v4)** |
| Automated Test Suite | `test/domain/`, `test/data/`, `test/ui/` | **Wajib (v4)** |
| Pipeline CI | `.github/workflows/ci.yml` (`flutter analyze` + `flutter test`) | **Wajib (v4)** |
| Konfigurasi Rilis Android/iOS | `android/app/build.gradle.kts`, `AndroidManifest.xml`, `ios/Runner/Info.plist` | **Wajib sebelum rilis** |

---

## 8. Kriteria Penerimaan (Acceptance Criteria & Definition of Done)

### 8.1 Kriteria Minimum (P0–P1: Stabilisasi & Zero Regression)
- [ ] Seluruh 7 tabel eksisting, RLS policies, tabel additive `wallet_transfers`, dan RPC atomik terdokumentasi di `supabase/migrations/` dan teruji di Supabase staging.
- [ ] Seluruh panggilan Gemini API berjalan melalui Supabase Edge Function ber-JWT tanpa `GEMINI_API_KEY` di APK.
- [ ] Polling `Stream.periodic(1s)` pada kategori telah dihapus dan seluruh provider terhubung ke `currentUserIdProvider`.
- [ ] Seluruh bug kritis P1 (`BR-02` s/d `BR-16`) tertutup tanpa merusak kompatibilitas `duwitku-bot`.
- [ ] `flutter analyze` dan `flutter test` lulus 100% di GitHub Actions CI.

### 8.2 Kriteria Tingkat Lanjut (P2–P3: Arsitektur, UI Overhaul & Rilis)
- [ ] Struktur folder telah bermigrasi ke `lib/core`, `lib/domain`, `lib/data`, `lib/ui/core`, dan `lib/ui/features`.
- [ ] `analytics_screen.dart` telah dipecah dan `receipt_review` + `voice_input_review` telah disatukan menjadi `TransactionBatchReviewScreen`.
- [ ] Seluruh layar utama mengikuti Design System v4 (0 hardcoded warna, Light/Dark WCAG AA, FAB tidak menutupi daftar).
- [ ] Fitur baru aktif penuh: AI Chat Assistant (`/chat_prompt`), Notifikasi/Reminder, Riwayat Transfer, Lupa Kata Sandi, dan Theme Switcher.
- [ ] Build rilis `flutter build appbundle --release` sukses menggunakan `applicationId` produksi, R8 minify, dan release keystore (tidak di-commit ke Git).

---

## 9. Rubrik Asesmen Kelengkapan PRD (Self-Audit)

```markdown
### [AI AGENT PRD AUDIT REPORT — DUWITKU v4.0]
- [x] Konteks & Scope Jelas: In-Scope dipisah tegas antara Baseline v3 (enhance/bugfix) dan Target v4, dilengkapi Out-of-Scope.
- [x] Spesifikasi Data Lengkap: Seluruh modul fungsional memuat tipe input, validasi, sumber data, dan pemetaan perbaikan v3 → v4.
- [x] Business Rules Unik: BR-01 s/d BR-16 bernomor urut, spesifik, dan memiliki lapisan penegakan (Client / Edge / Postgres RPC / RLS).
- [x] Pencegahan Manipulasi & Race Condition Client: BR-04 & BR-05 mewajibkan mutasi saldo/transfer di Postgres RPC atomik; BR-13 melarang API key di APK.
- [x] Non-Functional Spec Realistis: Stack Flutter/Dart/Riverpod/Supabase/Edge Functions, performa, WCAG AA, dan standar kode terukur.
- [x] Acceptance Criteria Testable: Seluruh checklist Bab 8 dapat diverifikasi secara objektif (Lulus / Gagal).

Skor Kelengkapan: 94 / 100
Catatan Tindak Lanjut: Konfirmasi mekanisme update saldo di repo eksternal `duwitku-bot` dan finalisasi detail fitur notifikasi dari branch `feat/notification` sebelum eksekusi migrasi SQL.
```
