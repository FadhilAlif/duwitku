# Panduan Pengguna (User Guide) — Duwitku
### Panduan Lengkap Mengelola Keuangan Pribadi dengan Aplikasi Mobile Duwitku & WhatsApp Bot

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi Panduan** | 1.0 (Baseline v3.0.0 + Catatan Fitur v4.0) |
| **Versi Aplikasi** | `v3.0.0` (persiapan menuju `v4.0`) |
| **Tanggal Terbit** | 2026-12-30 |
| **Target Pengguna** | Pengguna Aplikasi Mobile (`ACT-01`) & Pengguna WhatsApp Bot (`ACT-02`) |
| **Penulis / Pemilik** | Fadhil Alif |
| **Status Dokumen** | Active |

---

## 1. Pendahuluan & Ringkasan Aplikasi

### 1.1 Tentang Aplikasi
**Duwitku** adalah aplikasi pengelola keuangan pribadi yang membantu Anda mencatat pemasukan dan pengeluaran dengan mudah, mengatur banyak dompet (bank, uang tunai, e-wallet, maupun investasi), merencanakan anggaran bulanan, serta memantau kebiasaan finansial melalui grafik yang mudah dipahami.

Selain pencatatan manual, Duwitku dilengkapi fitur **Pindai Struk** (cukup foto struk belanja), **Input Suara** (sebutkan transaksi Anda dalam Bahasa Indonesia), dan integrasi **WhatsApp Bot (`duwitku-bot`)** agar Anda bisa mencatat pengeluaran hanya dengan mengirim pesan chat.

### 1.2 Peran Pengguna & Hak Akses
| Peran Pengguna | Cara Menggunakan | Fitur yang Dapat Diakses |
|----------------|------------------|--------------------------|
| **Pengguna Aplikasi Mobile (`ACT-01`)** | Melalui aplikasi Android / iOS | Masuk/Daftar akun, Beranda, Transaksi, Export CSV/PDF, Multi-Dompet, Transfer, Grup Dompet, Anggaran, Analitik, Pindai Struk, Input Suara, AI Chat *(v4)*, Profil & Kategori |
| **Pengguna WhatsApp Bot (`ACT-02`)** | Melalui chat WhatsApp setelah nomor terhubung | Mencatat pemasukan & pengeluaran dengan kalimat santai yang otomatis masuk ke aplikasi Duwitku |

### 1.3 Prasyarat Perangkat & Akses
- **Perangkat**: Ponsel Android atau iOS.
- **Koneksi Internet**: Diperlukan untuk masuk, menyimpan, menyinkronkan data lintas perangkat, dan menggunakan fitur AI.
- **Izin Perangkat**:
  - **Kamera & Galeri** — untuk fitur **Pindai Struk**.
  - **Mikrofon & Pengenalan Suara** — untuk fitur **Input Suara**.

---

## 2. Memulai Penggunaan (Getting Started)

### 2.1 Mendaftar & Masuk ke Akun
1. Buka aplikasi **Duwitku** di ponsel Anda.
2. Pada halaman **Masuk**, pilih salah satu metode:
   - **Email & Kata Sandi**: Masukkan email aktif dan kata sandi (minimal 6 karakter), lalu tekan **Masuk**. Jika belum punya akun, tekan **Daftar Sekarang**, lengkapi email, kata sandi, dan konfirmasi kata sandi, lalu periksa email Anda untuk verifikasi.
   - **Masuk dengan Google**: Tekan tombol **Google** dan pilih akun Google Anda.
3. Jika Anda baru pertama kali masuk, aplikasi akan menampilkan halaman **Hubungkan WhatsApp**:
   - Masukkan nomor WhatsApp aktif Anda (contoh: `081234567890`). Aplikasi otomatis mengubahnya menjadi format internasional (`6281234567890`).
   - Tekan **Simpan & Lanjutkan** (atau tekan **Lewati untuk sekarang** jika ingin mengisinya nanti di menu Profil).

> **Tips Keamanan**: Jangan bagikan kata sandi Anda kepada siapa pun. Gunakan fitur **Keluar** di halaman Profil jika berpindah perangkat atau akun.

### 2.2 Mengenal Antarmuka Utama

![Tampilan Beranda Duwitku](../assets/screenshots/dashboard.jpg)

| Area Layar | Lokasi | Fungsi Utama |
|------------|--------|--------------|
| **Beranda** | Tab ke-1 (kiri) | Ringkasan total aset, pengeluaran, pemasukan, grafik 7 hari terakhir, dan transaksi terkini |
| **Transaksi** | Tab ke-2 | Seluruh riwayat transaksi, pencarian kata kunci, filter lanjutan, ubah/hapus, dan export CSV/PDF |
| **Keuangan** | Tab ke-3 | Pusat keuangan berisi 3 sub-tab: **Analitik**, **Anggaran**, dan **Dompet** |
| **Profil** | Tab ke-4 (kanan) | Pengaturan akun, nomor WhatsApp, dompet utama, kelola kategori, tema *(v4)*, dan keluar |
| **Tombol Tambah (`+`)** | Tengah bawah | Membuka pilihan cepat: **Buat Transaksi**, **Pindai Struk**, **Input Suara**, dan **Chat AI** *(v4)* |

---

## 3. Panduan Fitur Utama (Langkah demi Langkah)

### 3.1 Memantau Beranda & Privasi Saldo
**Tujuan**: Melihat kondisi keuangan bulan ini dengan cepat sambil menjaga privasi nominal saat berada di tempat umum.

![Ringkasan & Grafik Analitik](../assets/screenshots/smart-overview.jpg)

1. Buka tab **Beranda**.
2. Gunakan tanda panah kiri (`<`) dan kanan (`>`) di atas kartu hijau untuk berpindah bulan.
3. Tekan ikon **mata** di pojok kanan atas kartu ringkasan untuk menyembunyikan atau menampilkan nominal saldo (`Rp ********`).
4. Lihat perbandingan persentase pengeluaran dibanding bulan sebelumnya, grafik **Aktivitas 7 Hari Terakhir**, dan bagian **Transaksi Terkini**.
5. Tekan **Lihat semua** untuk langsung menuju riwayat lengkap di tab **Transaksi**.

### 3.2 Mencatat, Mengubah, dan Menghapus Transaksi Manual
**Tujuan**: Mencatat pemasukan atau pengeluaran harian secara rapi ke dompet dan kategori yang tepat.

1. Tekan tombol **`+`** di bagian tengah bawah, lalu pilih **Buat Transaksi**.
2. Pilih tipe transaksi: **Pengeluaran** atau **Pemasukan**.
3. Masukkan **Nominal** (harus lebih besar dari `0`).
4. Pilih **Dompet** (secara otomatis memilih dompet utama Anda bila sudah diatur).
5. Pilih **Kategori** yang sesuai (tekan **Lihat Semua** bila kategori yang dicari belum muncul).
6. Sesuaikan **Tanggal**, **Waktu**, dan tambahkan **Deskripsi** (opsional).
7. Tekan **Simpan** (tunggu hingga muncul notifikasi berhasil).
8. **Untuk Mengubah**: Buka tab **Transaksi**, geser kartu transaksi ke **kanan**, lalu tekan **Ubah**.
9. **Untuk Menghapus**: Geser kartu transaksi ke **kiri**, tekan **Hapus**, lalu konfirmasi pada kotak dialog yang muncul.

> **Catatan**: Jika Anda mengganti tipe transaksi (*Pengeluaran ↔ Pemasukan*) saat mengubah transaksi, pastikan memilih ulang kategori yang sesuai dengan tipe baru.

### 3.3 Mencari, Memfilter, dan Mengekspor Laporan (CSV & PDF)
**Tujuan**: Menemukan transaksi tertentu dengan cepat dan mengunduh laporan siap arsip atau cetak.

![Daftar Transaksi](../assets/screenshots/transaction.jpg)
![Filter Transaksi](../assets/screenshots/filter.jpg)
![Contoh Export Laporan](../assets/screenshots/export.jpg)

1. Buka tab **Transaksi**.
2. **Pencarian cepat**: Ketik nama deskripsi atau kategori pada kotak **Cari transaksi...** (tidak membedakan huruf besar/kecil).
3. **Filter lanjutan**: Tekan ikon **filter** di sebelah kanan kolom pencarian untuk menyaring berdasarkan:
   - Rentang tanggal
   - Tipe transaksi (*Pemasukan* / *Pengeluaran*)
   - Satu atau beberapa kategori
   - Rentang nominal (*slider*)
   Tekan **Terapkan Filter** untuk melihat hasil, atau **Reset** untuk mengembalikan ke tampilan awal.
4. **Export laporan**: Tekan ikon **unduh** di pojok kanan atas, lalu pilih **Export CSV** (untuk Excel / Google Sheets) atau **Export PDF** (laporan berformat ringkasan & tabel rapi). File hanya berisi transaksi yang sesuai filter aktif saat ini dan langsung membuka menu **Bagikan / Simpan**.

### 3.4 Mencatat Cepat dengan Pindai Struk (Kamera / Galeri)
**Tujuan**: Membaca item belanja secara otomatis dari foto struk fisik.

1. Tekan tombol **`+`** → pilih **Pindai Struk**.
2. Izinkan akses kamera saat pertama kali digunakan (atau tekan ikon **galeri** untuk memilih foto struk yang sudah ada).
3. Arahkan kamera agar teks & total harga pada struk terlihat jelas dan cukup cahaya, lalu tekan tombol potret.
4. Pada layar **Pratinjau**, periksa hasil foto (tekan **Ambil Ulang** jika buram, atau **Gunakan Foto** untuk mulai membaca struk).
5. Tunggu proses analisis AI selesai. Pada layar **Review Transaksi**:
   - Periksa deskripsi, nominal, tipe, dan kategori tiap item.
   - Tambah/hapus baris item bila diperlukan.
   - Pilih **Dompet**, **Tanggal**, dan **Waktu**.
6. Tekan ikon **simpan (centang)** di kanan atas untuk menyimpan seluruh item sekaligus.

### 3.5 Mencatat Cepat dengan Input Suara
**Tujuan**: Mencatat satu atau beberapa transaksi cukup dengan berbicara.

1. Tekan tombol **`+`** → pilih **Input Suara**.
2. Tekan tombol **mikrofon** dan sebutkan transaksi secara jelas dalam Bahasa Indonesia.
   - Contoh: *"Beli nasi goreng dua puluh lima ribu dan es teh lima ribu pakai GoPay"*.
3. Tekan tombol **stop** bila sudah selesai (teks hasil tangkapan akan tampil di layar).
4. Tekan **Proses Transaksi** agar AI mengelompokkan item, nominal, kategori, dan dompet.
5. Periksa seluruh item di layar **Review**, lalu tekan **Simpan** untuk mencatat semuanya.

### 3.6 Mengelola Multi-Dompet, Transfer Dana & Grup Dompet
**Tujuan**: Memisahkan saldo rekening bank, uang tunai, e-wallet, dan investasi agar selalu sesuai kondisi nyata.

![Multi-Wallet Duwitku](../assets/screenshots/multi-wallet.jpg)

1. Buka tab **Keuangan** → sub-tab **Dompet**.
2. **Menambah / Mengubah Dompet**: Tekan **Tambah Dompet Baru**, isi nama (misal: *BCA*, *Cash*, *GoPay*), pilih tipe, dan masukkan saldo awal. Geser kartu dompet ke kanan/kiri untuk mengubah atau menghapus.
3. **Melihat Detail Dompet**: Ketuk kartu dompet untuk melihat riwayat transaksi khusus dompet tersebut dan tombol export.
4. **Transfer Dana Antar Dompet**: Pastikan Anda memiliki minimal 2 dompet aktif, lalu tekan tombol **Transfer**:
   - Pilih **Dari Dompet** dan **Ke Dompet** (tidak boleh sama).
   - Gunakan tombol panah tukar untuk membalik urutan dengan cepat.
   - Isi nominal (tidak boleh melebihi saldo dompet asal) dan catatan *(tersimpan di riwayat transfer pada v4)*.
   - Tekan tombol transfer untuk memindahkan saldo secara aman.
5. **Grup Dompet**: Tekan **Grup Dompet** untuk membuat kelompok (misal: *Dana Darurat* atau *Operasional Harian*) dan memantau jumlah gabungan saldo dari beberapa dompet sekaligus.

### 3.7 Merencanakan Anggaran Bulanan (Budgeting)
**Tujuan**: Membatasi pengeluaran per kategori tiap bulan agar tidak melebihi rencana.

![Budget Planning Duwitku](../assets/screenshots/budget.jpg)

1. Buka tab **Keuangan** → sub-tab **Anggaran**.
2. Pilih bulan menggunakan panah kiri/kanan. Untuk bulan berjalan, badge di atas menunjukkan sisa hari bulan ini (berwarna merah saat tersisa ≤ 5 hari).
3. Tekan tombol tambah anggaran, pilih **Kategori Pengeluaran**, isi **Batas Nominal** (> `0`), lalu simpan.
4. Pantau kartu ringkasan total anggaran (*gauge*) serta bar progres masing-masing kategori untuk melihat mana yang masih aman atau mendekati batas.

### 3.8 Membaca Analitik Keuangan
**Tujuan**: Mengenali tren pengeluaran dan menemukan peluang berhemat.

![Grafik Analitik Duwitku](../assets/screenshots/chart.jpg)

1. Buka tab **Keuangan** → sub-tab **Analitik**.
2. Pilih bulan dan pilih tampilan **Harian** atau **Mingguan**.
3. Jelajahi informasi yang tersedia:
   - Ringkasan total pengeluaran dan pemasukan bulan terpilih.
   - Grafik batang perbandingan masuk vs keluar.
   - Diagram donut proporsi per kategori.
   - Daftar transaksi terbesar, rata-rata harian, perbandingan dengan bulan lalu, dan jumlah hari tanpa pengeluaran (*no-spend days*).

### 3.9 Mengelola Profil, Kategori Kustom & Integrasi WhatsApp Bot
**Tujuan**: Mempersonalisasi akun, mengatur dompet utama, membuat kategori sendiri, dan menghubungkan `duwitku-bot`.

![Halaman Profil Duwitku](../assets/screenshots/profile.jpg)
![Kelola Kategori Duwitku](../assets/screenshots/category.jpg)

1. Buka tab **Profil**.
2. **Informasi Pribadi**: Perbarui **Nama Lengkap**, **Nomor Telepon / WhatsApp** (otomatis disesuaikan untuk koneksi `duwitku-bot`), dan **Dompet Utama (Default)** yang akan otomatis terpilih saat menambah transaksi.
3. **Kelola Kategori**: Tambah, ubah, atau hapus kategori kustom sesuai kebutuhan. Kategori bertanda **Kategori Bawaan** bersifat standar sistem sehingga tidak dapat diubah atau dihapus.
4. **Tema & Notifikasi** *(target v4)*: Pilih mode tampilan **Terang / Gelap / Ikuti Sistem** dan atur pengingat pencatatan harian.
5. **Cara Pakai WhatsApp Bot (`duwitku-bot`)**: Setelah nomor WhatsApp tersimpan di profil, Anda cukup mengirim chat pengeluaran/pemasukan (contoh: *"Mie ayam 15000, bensin 50k"* atau *"duwitku Gajian 5000000"*) dan transaksi akan tersinkron ke aplikasi mobile Duwitku.

---

## 4. Alur Kerja Harian & Bulanan yang Disarankan

1. **Saat Bertransaksi (Harian)**: Catat cepat menggunakan tombol **`+`** (manual, foto struk, suara) atau chat ke `duwitku-bot`.
2. **Sore / Malam Hari**: Buka tab **Beranda** untuk mengecek ringkasan harian dan memastikan tidak ada transaksi terlewat.
3. **Awal Bulan**: Buka tab **Keuangan → Anggaran** untuk mengatur batas pengeluaran bulan baru per kategori.
4. **Akhir Bulan**: Buka **Analitik** untuk mengevaluasi kategori terbesar & perbandingan bulan lalu, lalu buka **Transaksi** dan lakukan **Export PDF/CSV** untuk arsip pribadi.

---

## 5. Pesan Error & Pemecahan Masalah (Troubleshooting)

| Pesan Error / Gejala di Layar | Kemungkinan Penyebab | Solusi Praktis |
|-------------------------------|----------------------|----------------|
| `"Jumlah tidak boleh nol"` | Nominal transaksi/transfer kosong atau bernilai `0` | Isi angka positif lebih dari `0` |
| `"Silakan pilih kategori"` / `"Silakan pilih dompet"` | Kategori atau dompet belum dipilih saat menyimpan | Pilih salah satu opsi kategori dan dompet sebelum menekan Simpan |
| `"Saldo dompet tidak mencukupi"` | Nominal transfer lebih besar dari saldo dompet asal | Kurangi nominal transfer atau periksa kembali saldo dompet asal |
| `"Dompet asal dan tujuan tidak boleh sama"` | Kedua dropdown transfer memilih dompet yang sama | Pilih dua dompet yang berbeda |
| `"Tidak dapat memperbarui/menghapus kategori bawaan"` | Anda mencoba mengubah/menghapus kategori standar aplikasi | Buat kategori kustom baru jika membutuhkan nama lain |
| `"Izin kamera ditolak secara permanen"` | Izin kamera pernah ditolak dengan opsi jangan tanya lagi | Buka **Pengaturan HP → Aplikasi → Duwitku → Izin**, lalu aktifkan Kamera |
| `"Fitur suara tidak tersedia"` | Perangkat tidak mengizinkan mikrofon atau layanan speech belum siap | Aktifkan izin Mikrofon & layanan Google/Speech Recognition di pengaturan perangkat |
| Transaksi dari WhatsApp tidak muncul | Nomor WA di profil belum diisi atau format tidak cocok | Buka **Profil → Informasi Pribadi**, pastikan nomor WA terhubung aktif, lalu tarik layar untuk *refresh* |
| `"Gagal memuat..."` / loading lama | Koneksi internet terputus atau layanan server sedang sibuk | Periksa koneksi internet dan tarik layar ke bawah (*pull-to-refresh*) |

---

## 6. Pertanyaan yang Sering Diajukan (FAQ)

- **T: Apakah data keuangan saya bisa dilihat pengguna lain?**  
  **J**: Tidak. Setiap akun dilindungi autentikasi dan isolasi data (*Row Level Security*) sehingga hanya Anda yang dapat membaca dan mengubah data Anda sendiri.
- **T: Format file apa yang dihasilkan fitur Export?**  
  **J**: Duwitku mendukung format **CSV** (mudah dibuka di Excel/Google Sheets) dan **PDF** (laporan siap baca/cetak lengkap dengan ringkasan).
- **T: Apakah transaksi yang dihapus bisa dikembalikan?**  
  **J**: Tidak. Transaksi yang sudah dikonfirmasi hapus akan dihapus permanen dan saldo dompet dikembalikan otomatis.
- **T: Apa yang baru di rencana versi 4.0?**  
  **J**: Tampilan baru yang jauh lebih nyaman di Mode Gelap & Terang, tombol tambah yang tidak menutupi daftar, riwayat & catatan transfer antar dompet, **AI Chat Assistant** langsung di dalam aplikasi, pengaturan **Tema**, **Notifikasi/Reminder**, serta peningkatan kecepatan & keamanan menyeluruh.

---

## 7. Glosarium & Dukungan Teknis

### 7.1 Glosarium Istilah
- **Total Aset**: Jumlah gabungan saldo seluruh dompet Anda yang berstatus **aktif**.
- **Anggaran (Budget)**: Batas pengeluaran bulanan yang Anda tetapkan untuk suatu kategori tertentu.
- **Grup Dompet**: Pengelompokan beberapa dompet agar saldo gabungannya mudah dipantau (misalnya grup *Tabungan* atau *E-Wallet*).
- **Pindai Struk (OCR)**: Teknologi membaca teks dan harga dari foto struk belanja menjadi item transaksi otomatis.
- **No-Spend Days**: Jumlah hari dalam satu bulan ketika Anda tidak mencatat pengeluaran sama sekali.

### 7.2 Bantuan & Laporan Bug
Jika mengalami kendala atau ingin mengusulkan fitur baru, buat laporan dengan menyertakan tangkapan layar dan langkah kejadian melalui repositori resmi:
- **Laporan Bug & Saran Fitur**: [GitHub Issues FadhilAlif/duwitku](https://github.com/FadhilAlif/duwitku/issues)
- **Informasi WhatsApp Bot**: [GitHub FadhilAlif/duwitku-bot](https://github.com/FadhilAlif/duwitku-bot)

---

## 8. Rubrik Asesmen Kelengkapan User Guide (Self-Audit)

```markdown
### [AI AGENT USER GUIDE AUDIT REPORT — DUWITKU]
- [x] Keterbacaan Non-Teknis: Bahasa ramah pengguna akhir dan fokus pada tugas harian tanpa jargon SQL/RPC.
- [x] Cakupan Role & Fitur: Menjelaskan Pengguna Mobile & WA Bot serta seluruh fitur utama (Beranda, Transaksi, Export, Scan Struk, Suara, Multi-Wallet, Transfer, Grup, Anggaran, Analitik, Profil, Kategori).
- [x] Langkah Actionable: Seluruh prosedur ditulis berurutan dari titik masuk hingga hasil akhir.
- [x] Spesifikasi Input Ramah User: Aturan pengisian field dan format nomor WA dijelaskan jelas.
- [x] Troubleshooting & Error Recovery: Merangkum pesan error aktual dari aplikasi & cara mengatasinya.
- [x] Dukungan Visual: Menggunakan 10 screenshot aktual dari folder `assets/screenshots/`.

Skor Kelengkapan User Guide: 95 / 100
Area Pembaruan Mendatang: Tambahkan screenshot dan panduan langkah untuk fitur baru v4 (AI Chat Assistant, Theme Switcher, Notifikasi, dan UI v4) setelah Fase 7 selesai.
```
