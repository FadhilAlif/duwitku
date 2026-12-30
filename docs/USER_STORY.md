# Backlog User Stories & Acceptance Criteria — Duwitku
### Lingkup Baseline Eksisting (v3.0.0) & Re-Engineering Target (v4.0)

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi** | 4.0-draft |
| **Tanggal Terbit** | 2026-12-30 |
| **Product Owner / Penulis** | Fadhil Alif |
| **Target Rilis** | Re-Engineering v4.0 (Branch `reengineer/v4`, Fase P0 → P3) |
| **Referensi Dokumen** | `docs/PRD.md` (v4.0-draft), `docs/USER_FLOW.md` (v4.0-draft), `docs/ARCHITECTURE.md` (v4.0-draft) |
| **Status Dokumen** | Groomed / Ready for Planning |

---

## 1. Ringkasan Epic & Indeks Backlog

### 1.1 Daftar Epic
| Kode Epic | Nama Epic | Deskripsi & Nilai Bisnis | Target Fase |
|-----------|-----------|--------------------------|-------------|
| **EP-01** | Autentikasi & Onboarding | Menjamin akses akun aman dan koneksi nomor WhatsApp ke `duwitku-bot` | P1 / P3 |
| **EP-02** | Dashboard & Transaksi Inti | Ringkasan akurat, pencarian/filter terisolasi, CRUD atomik, & export CSV/PDF | P0–P1 |
| **EP-03** | Multi-Wallet & Transfer | Pengelolaan sumber dana konsisten, transfer atomik ber-riwayat, & grup dompet | P0–P1 / P3 |
| **EP-04** | Anggaran & Analitik Visual | Perencanaan batas pengeluaran akurat & insight visual yang teruji unit test | P1–P2 |
| **EP-05** | AI Multi-Modal & Ekosistem Bot | Scan Struk, Input Suara, Unified Batch Review, dan AI Chat Assistant aman | P0–P3 |
| **EP-06** | Profil, Kategori & Personalisasi | Pengelolaan akun, kategori kustom tanpa polling, Theme Switcher, & Notifikasi | P0–P3 |
| **EP-07** | Fondasi Teknis, Keamanan & UI v4 | Migrasi arsitektur, Edge Functions, Design System v4, testing, CI & kesiapan rilis | P0–P3 |

### 1.2 Indeks User Stories
| ID Story | Epic | Judul Ringkas User Story | Prioritas (MoSCoW) | SP | Status | Ref (`BR` / `UF`) |
|----------|------|--------------------------|--------------------|----|--------|-------------------|
| **US-01** | EP-01 | Login Email/Google, Register, & Lupa Kata Sandi | Must Have | 3 | Existing + Enhance | `BR-01`, `BR-16`, `UF-01` |
| **US-02** | EP-01 | Onboarding & Normalisasi Nomor WhatsApp Bot | Must Have | 2 | Existing + Bugfix | `BR-10`, `UF-01`, `UF-08` |
| **US-03** | EP-02 | Dashboard Beranda Terisolasi & Toggle Privasi | Must Have | 3 | Existing + Bugfix | `BR-06`, `BR-07`, `UF-02` |
| **US-04** | EP-02 | Daftar, Pencarian, & Filter Multi-Kriteria Transaksi | Must Have | 3 | Existing + Bugfix | `BR-07`, `BR-14`, `UF-03` |
| **US-05** | EP-02 | CRUD Transaksi Manual dengan Update Saldo Atomik | Must Have | 5 | Existing + Bugfix | `BR-02..04`, `BR-11..12`, `UF-04` |
| **US-06** | EP-02 | Export Laporan CSV & PDF Sesuai Filter Aktif | Must Have | 2 | Existing | `BR-08`, `UF-03` |
| **US-07** | EP-03 | CRUD Dompet & Layar Detail Dompet Reaktif | Must Have | 3 | Existing + Bugfix | `BR-06`, `BR-12`, `UF-06` |
| **US-08** | EP-03 | Transfer Dana Atomik & Riwayat Transfer | Must Have | 5 | Existing + Enhance | `BR-02`, `BR-05`, `BR-11`, `UF-06` |
| **US-09** | EP-03 | Manajemen Grup Dompet Tanpa N+1 Query | Should Have | 3 | Existing + Enhance | `BR-12`, `UF-06` |
| **US-10** | EP-04 | Perencanaan Anggaran Bulanan Akurat | Must Have | 3 | Existing + Bugfix | `BR-02`, `BR-11..12`, `BR-15`, `UF-07` |
| **US-11** | EP-04 | Visual Analytics Modular (7 Komponen + Calculator) | Should Have | 5 | Re-Engineering | `UF-07` |
| **US-12** | EP-05 | Scan Struk OCR Aman & Unified Batch Review | Must Have | 5 | Existing + Enhance | `BR-04`, `BR-11`, `BR-13`, `UF-05` |
| **US-13** | EP-05 | Input Suara AI Aman & Unified Batch Review | Must Have | 5 | Existing + Bugfix | `BR-04`, `BR-11`, `BR-13`, `UF-05` |
| **US-14** | EP-05 | AI Chat Financial Assistant (`/chat_prompt`) | Could Have | 5 | New v4 (Stub → Aktif) | `BR-13`, `UF-05` |
| **US-15** | EP-06 | Edit Profil, Kategori Bebas Polling, Tema & Notifikasi | Should Have | 5 | Existing + Enhance | `BR-09..10`, `BR-16`, `UF-08` |
| **US-16** | EP-07 | Security Edge Proxy, Design System v4, Testing, CI & Release | Must Have | 8 | Re-Engineering | `BR-01`, `BR-13`, `BR-16`, `UF-08` |

> **Skala Story Points (SP)**: `2` (Kecil) | `3` (Sedang) | `5` (Kompleks) | `8` (Inisiatif Lintas Layer — dipecah ke task P0–P3 di `docs/PROGRESS.md`).

---

## 2. Standar Kualitas Eksekusi (DoR & DoD)

### 2.1 Definition of Ready (DoR)
- [ ] Pernyataan story (`Sebagai / Saya ingin / Sehingga`) jelas dan bernilai bisnis nyata.
- [ ] Acceptance Criteria ditulis lengkap dalam format `Given - When - Then` (Happy Path + Negative/Edge Path).
- [ ] Aturan bisnis (`BR-XX`) dan kontrak teknis (skema/RPC/Edge) sudah tercantum di `docs/PRD.md` dan `docs/ARCHITECTURE.md`.
- [ ] Prasyarat migrasi SQL atau staging environment telah teridentifikasi.

### 2.2 Definition of Done (DoD)
- [ ] Seluruh Acceptance Criteria lulus verifikasi manual di local atau automated test.
- [ ] Tidak melanggar aturan ❌ di `AGENTS.md` Bab 3 (tanpa direct Supabase di UI, tanpa hardcoded color di layar v4, tanpa API key di APK).
- [ ] `flutter analyze` menghasilkan 0 error/warning dan `flutter test` lulus 100%.
- [ ] Checkbox & Log Aktivitas pada `docs/PROGRESS.md` telah diperbarui.

---

## 3. Detail User Stories & Acceptance Criteria

### 3.1 `US-01`: Login Email/Google, Register, & Lupa Kata Sandi
- **Epic**: `EP-01` | **Prioritas**: Must Have | **Estimasi**: 3 SP | **Ref**: `BR-01`, `BR-16`, `UF-01`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mendaftar, masuk menggunakan email/password atau Google Sign-In, serta memulihkan kata sandi jika lupa, **sehingga** data keuangan pribadi saya aman dan dapat diakses kembali.
- **AC-01.1 (Login Valid)**: **Given** pengguna berada di `SCR-02`, **When** pengguna memasukkan email & kata sandi valid atau memilih Google Sign-In, **Then** sesi Supabase aktif terbentuk dan pengguna diarahkan ke pemeriksaan profil (`SCR-04` atau `SCR-05`) tanpa delay artifisial 2 detik.
- **AC-01.2 (Validasi Kredensial Salah)**: **Given** email/kata sandi salah atau format tidak valid, **When** tombol Masuk ditekan, **Then** sistem menampilkan pesan error ramah tanpa mengosongkan field email dan mengaktifkan kembali tombol.
- **AC-01.3 (Logout Bersih — `BR-16`)**: **Given** pengguna menekan Logout (`MOD-06`), **When** pengguna mengonfirmasi keluar, **Then** sesi berakhir, seluruh stream/cache berbasis `currentUserIdProvider` direset, dan layar kembali ke `SCR-02`.
- **AC-01.4 (Lupa Kata Sandi — v4)**: **Given** pengguna lupa kata sandi di `SCR-02`, **When** pengguna memasukkan email terdaftar dan menekan Kirim Link Reset, **Then** Supabase mengirim email pemulihan kata sandi dan menampilkan konfirmasi sukses.

### 3.2 `US-02`: Onboarding & Normalisasi Nomor WhatsApp Bot
- **Epic**: `EP-01` | **Prioritas**: Must Have | **Estimasi**: 2 SP | **Ref**: `BR-10`, `UF-01`, `UF-08`
> **Sebagai** Pengguna Mobile & WA Bot (`ACT-01`/`ACT-02`), **saya ingin** menyimpan nomor WhatsApp saat onboarding meskipun baris profil saya belum ada, **sehingga** integrasi dengan `duwitku-bot` langsung berfungsi tanpa error.
- **AC-02.1 (Upsert Profil Baru — `BR-10`)**: **Given** user baru login lewat Google dan row di tabel `profiles` belum ada, **When** user mengisi nomor `081234567890` di `SCR-04` dan menekan Simpan, **Then** sistem menormalisasi menjadi `6281234567890`, menjalankan `.upsert()`, dan membuka `SCR-05`.
- **AC-02.2 (Validasi Nomor Terlalu Pendek)**: **Given** user mengetik kurang dari 9 digit, **When** menekan Simpan, **Then** validasi inline menolak pengiriman.
- **AC-02.3 (Lewati Onboarding)**: **Given** user belum ingin menghubungkan WhatsApp, **When** menekan Lewati, **Then** user tetap dapat masuk ke `SCR-05` dan menghubungkannya nanti lewat `SCR-20`.

### 3.3 `US-03`: Dashboard Beranda Terisolasi & Toggle Privasi
- **Epic**: `EP-02` | **Prioritas**: Must Have | **Estimasi**: 3 SP | **Ref**: `BR-06`, `BR-07`, `UF-02`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** melihat ringkasan pengeluaran, pemasukan, total aset aktif, dan aktivitas 7 hari terakhir secara akurat di Beranda, **sehingga** kondisi keuangan saya terbaca sekilas tanpa bias filter halaman lain.
- **AC-03.1 (Isolasi Filter — `BR-07`)**: **Given** user mengaktifkan filter kategori/nominal di `SCR-07`, **When** user membuka `SCR-06` (Beranda), **Then** seluruh total dan grafik Beranda tetap menampilkan data penuh bulan terpilih di Beranda.
- **AC-03.2 (Chart 7 Hari Lintas Bulan)**: **Given** tanggal hari ini berada pada tanggal 1–6 awal bulan, **When** grafik *Aktivitas 7 Hari Terakhir* dimuat, **Then** data dari akhir bulan sebelumnya ikut terhitung dan label hari tampil jelas (`Sen`, `Sel`, `Rab`, dst.).
- **AC-03.3 (Transaksi Terkini & Konsistensi Aset — `BR-06`)**: **Given** hari ini belum ada transaksi baru, **When** Beranda dibuka, **Then** bagian *Transaksi Terkini* menampilkan 5–10 transaksi terbaru dan angka Total Aset sama persis dengan jumlah dompet `is_active = true` di `SCR-11`.
- **AC-03.4 (Error State & Privasi Persisten)**: **Given** gagal memuat data atau user mematikan ikon mata saldo, **When** aplikasi dibuka ulang / gagal koneksi, **Then** preferensi sembunyikan saldo tetap tersimpan dan error state menampilkan tombol Coba Lagi.

### 3.4 `US-04`: Daftar, Pencarian, & Filter Multi-Kriteria Transaksi
- **Epic**: `EP-02` | **Prioritas**: Must Have | **Estimasi**: 3 SP | **Ref**: `BR-07`, `BR-14`, `UF-03`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mencari dan memfilter transaksi berdasarkan tanggal, tipe, kategori, dan nominal, **sehingga** saya cepat menemukan catatan tertentu.
- **AC-04.1 (Pencarian Case-Insensitive Tersinkron)**: **Given** user berada di `SCR-07`, **When** mengetik kata kunci lalu berpindah tab dan kembali lagi, **Then** isi kolom teks tetap sinkron dengan daftar terfilter (berkat `StatefulShellRoute` & controller terhubung).
- **AC-04.2 (Reset Filter Termasuk `amountRange`)**: **Given** user mengatur rentang nominal, kategori, dan tipe di `MOD-02`, **When** menekan Reset, **Then** seluruh filter termasuk `amountRange` kembali ke `null` / default bulan ini.
- **AC-04.3 (Safe Parsing `source_type` — `BR-14`)**: **Given** database memuat transaksi dari bot dengan `source_type = 'whatsapp'`, **When** stream transaksi dimuat, **Then** tidak terjadi exception dan seluruh daftar tetap tampil normal.

### 3.5 `US-05`: CRUD Transaksi Manual dengan Update Saldo Atomik
- **Epic**: `EP-02` | **Prioritas**: Must Have | **Estimasi**: 5 SP | **Ref**: `BR-02..04`, `BR-11..12`, `UF-04`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** menambah, mengubah, dan menghapus transaksi manual secara aman, **sehingga** saldo dompet selalu akurat tanpa duplikasi atau error diam-diam.
- **AC-05.1 (Anti Double-Submit — `BR-11`)**: **Given** form `SCR-13` valid, **When** user mengetuk tombol Simpan 2 kali dengan sangat cepat, **Then** tombol langsung nonaktif saat klik pertama dan hanya 1 transaksi yang tersimpan serta saldo berubah 1 kali.
- **AC-05.2 (Validasi Nominal, Kategori, & Dompet — `BR-02`, `BR-03`)**: **Given** nominal `0`/kosong, kategori belum dipilih, atau dompet belum dipilih, **When** menekan Simpan, **Then** sistem menolak penyimpanan dengan pesan spesifik.
- **AC-05.3 (Edit & Ganti Tipe Transaksi)**: **Given** user membuka transaksi `expense` dalam mode Edit di `SCR-13`, **When** user mengganti toggle ke `income`, **Then** kategori lama di-reset dan tidak otomatis dikembalikan ke kategori `expense`.
- **AC-05.4 (RPC Atomik & Error Handling Hapus — `BR-04`, `BR-12`)**: **Given** user menghapus transaksi via swipe atau tombol setelah konfirmasi `MOD-05`, **When** server sukses/gagal, **Then** jika sukses saldo dompet langsung kembali via RPC atomik; jika gagal muncul snackbar error dan item tidak hilang dari UI.

### 3.6 `US-06`: Export Laporan CSV & PDF Sesuai Filter Aktif
- **Epic**: `EP-02` | **Prioritas**: Must Have | **Estimasi**: 2 SP | **Ref**: `BR-08`, `UF-03`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mengekspor transaksi terfilter ke CSV atau PDF, **sehingga** saya dapat menyimpan arsip atau membagikannya ke pihak lain.
- **AC-06.1 (Sinkron Filter Aktif — `BR-08`)**: **Given** user memfilter transaksi tertentu di `SCR-07` atau membuka `SCR-18` (Detail Dompet), **When** memilih Export CSV atau PDF, **Then** isi file hanya berisi baris transaksi yang tampil dan native share sheet terbuka.
- **AC-06.2 (Empty Export Guard)**: **Given** tidak ada transaksi yang cocok dengan filter, **When** melihat menu `SCR-07`, **Then** aksi Export disembunyikan atau menampilkan info bahwa data kosong.

### 3.7 `US-07`: CRUD Dompet & Layar Detail Dompet Reaktif
- **Epic**: `EP-03` | **Prioritas**: Must Have | **Estimasi**: 3 SP | **Ref**: `BR-06`, `BR-12`, `UF-06`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mengelola banyak dompet dan melihat detail transaksi per dompet secara real-time, **sehingga** saya tahu posisi dana di setiap bank, tunai, atau e-wallet.
- **AC-07.1 (Konsistensi Total Aset — `BR-06`)**: **Given** terdapat 1 dompet dengan `is_active = false`, **When** user membuka `SCR-11` dan `SCR-06`, **Then** keduanya menampilkan Total Aset yang hanya menghitung dompet `is_active = true`.
- **AC-07.2 (Detail Dompet Reaktif)**: **Given** user membuka `SCR-18` Detail Dompet dan menghapus 1 transaksi di dalamnya, **When** penghapusan selesai, **Then** saldo di kartu header Detail Dompet langsung berubah otomatis tanpa harus keluar layar.

### 3.8 `US-08`: Transfer Dana Atomik & Riwayat Transfer
- **Epic**: `EP-03` | **Prioritas**: Must Have | **Estimasi**: 5 SP | **Ref**: `BR-02`, `BR-05`, `BR-11`, `UF-06`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** memindahkan dana antar dompet beserta catatannya secara atomik, **sehingga** mutasi antar rekening saya akurat dan terlacak.
- **AC-08.1 (Transfer Sukses Atomik — `BR-05`)**: **Given** user memiliki 2 dompet aktif dan saldo dompet asal ≥ nominal transfer, **When** menekan Transfer, **Then** RPC `transfer_funds_atomic` memotong dompet asal, menambah dompet tujuan, dan menyimpan record beserta `note` ke tabel `wallet_transfers` dalam 1 transaksi DB.
- **AC-08.2 (Validasi Transfer Gagal)**: **Given** dompet asal = tujuan, nominal `≤ 0`, atau saldo asal kurang, **When** menekan Transfer, **Then** request ditolak dengan pesan jelas dan saldo kedua dompet tidak berubah.

### 3.9 `US-09`: Manajemen Grup Dompet Tanpa N+1 Query
- **Epic**: `EP-03` | **Prioritas**: Should Have | **Estimasi**: 3 SP | **Ref**: `BR-12`, `UF-06`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mengelompokkan dompet (misal: Tabungan, Operasional), **sehingga** saya bisa memantau subtotal tiap portofolio secara instan.
- **AC-09.1 (CRUD Grup & Anggota Reaktif)**: **Given** user menambah/mengubah anggota grup di `SCR-19`, **When** disimpan, **Then** subtotal saldo grup langsung terbarui tanpa N+1 query berulang di setiap emit stream.
- **AC-09.2 (Hapus Grup Aman — `BR-12`)**: **Given** user menghapus sebuah grup setelah konfirmasi `MOD-05`, **When** penghapusan berhasil, **Then** grup dan relasi `wallet_group_members` terhapus tetapi dompet di dalamnya tetap utuh.

### 3.10 `US-10`: Perencanaan Anggaran Bulanan Akurat
- **Epic**: `EP-04` | **Prioritas**: Must Have | **Estimasi**: 3 SP | **Ref**: `BR-02`, `BR-11..12`, `BR-15`, `UF-07`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** menetapkan batas pengeluaran bulanan per kategori dan memantau sisa hari yang akurat, **sehingga** pengeluaran saya tetap terkendali hingga akhir bulan.
- **AC-10.1 (Akurasi Sisa Hari & Overlap Tanggal — `BR-15`)**: **Given** anggaran aktif tanggal 1 s/d akhir bulan, **When** user membuka `SCR-10`, **Then** anggaran tersebut selalu tampil (inklusif) dan indikator `daysRemaining` akurat berdasarkan tanggal kalender tanpa jam.
- **AC-10.2 (Immutability Provider State)**: **Given** daftar anggaran dirender ulang di `SCR-10`, **When** sorting dilakukan, **Then** kode menyalin list terlebih dahulu tanpa memutasi state provider di dalam `build()`.

### 3.11 `US-11`: Visual Analytics Modular (7 Komponen + Calculator)
- **Epic**: `EP-04` | **Prioritas**: Should Have | **Estimasi**: 5 SP | **Ref**: `UF-07`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** melihat grafik pengeluaran/pemasukan harian & mingguan, proporsi kategori, transaksi terbesar, rata-rata harian, perbandingan MoM, dan hari tanpa pengeluaran, **sehingga** saya memahami kebiasaan belanja saya.
- **AC-11.1 (Modularitas & Akurasi Perhitungan)**: **Given** `analytics_screen.dart` telah dipecah menjadi 7 modul widget + `AnalyticsCalculator` pure Dart, **When** unit test dijalankan dengan dataset transaksi campuran, **Then** seluruh metrik (termasuk perbandingan MoM & no-spend days) akurat 100% dan tiap file UI ≤ 400 baris.

### 3.12 `US-12`: Scan Struk OCR Aman & Unified Batch Review
- **Epic**: `EP-05` | **Prioritas**: Must Have | **Estimasi**: 5 SP | **Ref**: `BR-04`, `BR-11`, `BR-13`, `UF-05`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** memotret struk belanja atau memilih dari galeri lalu meninjau hasil ekstraksi AI sebelum menyimpan, **sehingga** saya tidak perlu mengetik item belanja satu per satu.
- **AC-12.1 (Proxy Edge Function & Anti-Orphan — `BR-13`)**: **Given** user menekan Gunakan Foto di pratinjau `SCR-14`, **When** Edge Function `analyze-receipt` gagal/timeout, **Then** foto **tidak** menjadi orphan file di Storage bucket `duwitku-receipt` dan error ramah ditampilkan.
- **AC-12.2 (Unified Batch Review & Atomic Save)**: **Given** OCR sukses mengembalikan daftar item, **When** user membuka `SCR-15` (`TransactionBatchReviewScreen`), mengubah kategori/dompet, dan menekan Simpan Semua, **Then** seluruh item tersimpan dalam 1 transaksi RPC `create_transactions_batch_atomic`.
- **AC-12.3 (Izin Kamera Ditolak)**: **Given** izin kamera ditolak permanen, **When** user membuka `SCR-14`, **Then** tampil tombol untuk membuka Pengaturan Aplikasi tanpa crash.

### 3.13 `US-13`: Input Suara AI Aman & Unified Batch Review
- **Epic**: `EP-05` | **Prioritas**: Must Have | **Estimasi**: 5 SP | **Ref**: `BR-04`, `BR-11`, `BR-13`, `UF-05`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** menyebutkan transaksi secara lisan dalam Bahasa Indonesia lalu meninjau hasilnya sebelum disimpan, **sehingga** pencatatan sambil beraktivitas menjadi jauh lebih cepat.
- **AC-13.1 (Safety Lifecycle & Enum Status)**: **Given** user keluar dari `SCR-16` saat proses pengenalan suara berlangsung, **When** callback speech terlambat datang, **Then** tidak muncul exception `setState called after dispose` dan teks error/placeholder tidak pernah terkirim ke `analyze-voice`.
- **AC-13.2 (Alur Review Bersama)**: **Given** Edge Function `analyze-voice` mengembalikan item termasuk deteksi dompet, **When** diarahkan ke `SCR-15`, **Then** dompet yang terdeteksi otomatis terpilih dan user dapat menyimpan massal secara atomik.

### 3.14 `US-14`: AI Chat Financial Assistant (`/chat_prompt`)
- **Epic**: `EP-05` | **Prioritas**: Could Have | **Estimasi**: 5 SP | **Ref**: `BR-13`, `UF-05`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** berinteraksi dengan asisten keuangan AI berbasis chat di dalam aplikasi, **sehingga** saya bisa bertanya ringkasan pengeluaran atau mencatat transaksi dengan kalimat bebas tanpa pindah ke WhatsApp.
- **AC-14.1 (Koneksi Aman ke `ai-chat`)**: **Given** user membuka `SCR-17` (`/chat_prompt`), **When** mengirim pesan, **Then** Edge Function `ai-chat` merespons menggunakan JWT user tanpa mengekspos API key di client.
- **AC-14.2 (Konfirmasi Sebelum Catat)**: **Given** AI mendeteksi niat pencatatan transaksi, **When** menampilkan item usulan, **Then** user dapat membuka `SCR-15` atau mengonfirmasi sebelum data benar-benar masuk database.

### 3.15 `US-15`: Edit Profil, Kategori Bebas Polling, Tema & Notifikasi
- **Epic**: `EP-06` | **Prioritas**: Should Have | **Estimasi**: 5 SP | **Ref**: `BR-09..10`, `BR-16`, `UF-08`
> **Sebagai** Pengguna Mobile (`ACT-01`), **saya ingin** mengatur nama, nomor WhatsApp, dompet utama, kategori kustom, tema Light/Dark/System, dan pengingat notifikasi, **sehingga** aplikasi sesuai preferensi pribadi saya.
- **AC-15.1 (Edit Profil Aman)**: **Given** user mengubah nomor WA menjadi `0857...` atau dompet default sebelumnya sudah dihapus, **When** membuka & menyimpan `SCR-20`, **Then** dropdown tidak crash dan nomor otomatis tersimpan dalam format `62857...` (`BR-10`).
- **AC-15.2 (Kategori Bebas Polling & Read-Only Default — `BR-09`)**: **Given** user berada di layar `ManageCategoriesScreen`, **When** layar terbuka selama 5 menit, **Then** tidak ada HTTP request polling periodik tiap 1 detik, dan kategori bawaan tidak menampilkan tombol ubah/hapus.
- **AC-15.3 (Theme Switcher Persisten)**: **Given** user memilih mode Gelap/Terang/Sistem di `SCR-12`, **When** aplikasi ditutup & dibuka kembali, **Then** pilihan tema tetap diterapkan secara otomatis.

### 3.16 `US-16`: Security Edge Proxy, Design System v4, Testing, CI & Release
- **Epic**: `EP-07` | **Prioritas**: Must Have | **Estimasi**: 8 SP | **Ref**: `BR-01`, `BR-13`, `BR-16`, `UF-08`
> **Sebagai** Developer / Pemilik Produk, **saya ingin** pondasi keamanan, arsitektur v4, Design System WCAG AA, automated test, CI, dan konfigurasi rilis produksi selesai rapi, **sehingga** Duwitku siap dikembangkan jangka panjang dan dirilis ke toko aplikasi.
- **AC-16.1 (Keamanan & CI)**: **Given** kode di-push ke PR di branch `reengineer/v4`, **When** GitHub Actions berjalan, **Then** `flutter analyze` (0 error/warning) & `flutter test` lulus 100%, serta tidak ada `GEMINI_API_KEY` maupun 7 paket mati di `pubspec.yaml`.
- **AC-16.2 (Design System v4)**: **Given** seluruh layar utama dirombak, **When** dijalankan pada Light & Dark Mode di layar 360dp, **Then** 0 warna hardcoded, kontras teks memenuhi WCAG AA, dan FAB tidak menimpa kartu konten.
- **AC-16.3 (Release Readiness)**: **Given** keystore rilis dikonfigurasi secara lokal, **When** menjalankan `flutter build appbundle --release`, **Then** build berhasil dengan `applicationId` final, R8 aktif, `<queries>` `RecognitionService` Android, dan `GIDClientID` iOS terpasang.

---

## 4. Matriks Ketertelusuran (Story Traceability Matrix)

| ID Story | Goal PRD (`G-XX`) | Business Rule (`BR-XX`) | User Flow (`UF-XX`) | Skenario AC |
|----------|-------------------|-------------------------|---------------------|-------------|
| `US-01` | `G-04` | `BR-01`, `BR-16` | `UF-01` | `AC-01.1`–`01.4` |
| `US-02` | `G-06` | `BR-10` | `UF-01`, `UF-08` | `AC-02.1`–`02.3` |
| `US-03` | `G-02`, `G-03` | `BR-06`, `BR-07` | `UF-02` | `AC-03.1`–`03.4` |
| `US-04` | `G-03`, `G-06` | `BR-07`, `BR-14` | `UF-03` | `AC-04.1`–`04.3` |
| `US-05` | `G-01`, `G-02` | `BR-02..04`, `BR-11..12` | `UF-04` | `AC-05.1`–`05.4` |
| `US-06` | `G-03` | `BR-08` | `UF-03` | `AC-06.1`–`06.2` |
| `US-07` | `G-02` | `BR-06`, `BR-12` | `UF-06` | `AC-07.1`–`07.2` |
| `US-08` | `G-02` | `BR-02`, `BR-05`, `BR-11` | `UF-06` | `AC-08.1`–`08.2` |
| `US-09` | `G-02` | `BR-12` | `UF-06` | `AC-09.1`–`09.2` |
| `US-10` | `G-03` | `BR-02`, `BR-11..12`, `BR-15` | `UF-07` | `AC-10.1`–`10.2` |
| `US-11` | `G-03`, `G-05` | - | `UF-07` | `AC-11.1` |
| `US-12` | `G-01`, `G-04` | `BR-04`, `BR-11`, `BR-13` | `UF-05` | `AC-12.1`–`12.3` |
| `US-13` | `G-01`, `G-04` | `BR-04`, `BR-11`, `BR-13` | `UF-05` | `AC-13.1`–`13.2` |
| `US-14` | `G-01`, `G-04` | `BR-13` | `UF-05` | `AC-14.1`–`14.2` |
| `US-15` | `G-05`, `G-06` | `BR-09..10`, `BR-16` | `UF-08` | `AC-15.1`–`15.3` |
| `US-16` | `G-04`, `G-05` | `BR-01`, `BR-13`, `BR-16` | `UF-08` | `AC-16.1`–`16.3` |

---

## 5. Rubrik Asesmen Kualitas User Story (INVEST Audit)

```markdown
### [AI AGENT USER STORY AUDIT REPORT — DUWITKU v4.0]
- [x] Independent & Small: Seluruh fitur dipisah per modul (US-01..US-15); US-16 dipecah ke task teknis kecil di docs/PROGRESS.md.
- [x] Valuable (Format Lengkap): Setiap story memuat peran, aksi, dan nilai bisnis yang terukur.
- [x] Testable (BDD Format): Seluruh Acceptance Criteria ditulis dalam Given-When-Then yang bisa langsung diubah ke test case.
- [x] Cakupan Negative Cases: Mencakup double-submit, orphan upload, nomor WA pendek, izin ditolak, dan unknown source_type.
- [x] Penegakan Boundary Arsitektur: Mutasi saldo atomik RPC dan proxy Gemini Edge Function tertulis eksplisit di AC.
- [x] Ketertelusuran Lengkap: Setiap US-XX terpetakan ke G-XX, BR-XX, UF-XX, dan AC-XX.

Skor Kualitas Backlog: 92 / 100
Rekomendasi: Pecah US-16 menjadi 4 sub-story terpisah saat mulai sprint eksekusi (Edge Proxy, Design System, Test Suite, Release Signing).
```
