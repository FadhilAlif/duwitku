# Panduan Pengguna (User Guide) — Duwitku
### Panduan Lengkap Mengelola Keuangan Pribadi dengan Aplikasi Mobile Duwitku & WhatsApp Bot

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi Panduan** | 2.0 (Duwitku v4.0.0) |
| **Versi Aplikasi** | `v4.0.0` |
| **Tanggal Terbit** | 2027-01-02 |
| **Target Pengguna** | Pengguna Aplikasi Mobile (`ACT-01`) & Pengguna WhatsApp Bot (`ACT-02`) |
| **Penulis / Pemilik** | Fadhil Alif |
| **Status Dokumen** | Active |

---

## 1. Pendahuluan & Ringkasan Aplikasi

### 1.1 Tentang Aplikasi
**Duwitku** adalah aplikasi pengelola keuangan pribadi yang membantu Anda mencatat pemasukan dan pengeluaran dengan mudah, mengatur banyak dompet (bank, uang tunai, e-wallet, maupun investasi), merencanakan anggaran bulanan, serta memantau kebiasaan finansial melalui grafik yang mudah dipahami.

Selain pencatatan manual, Duwitku dilengkapi fitur **Pindai Struk** (cukup foto struk belanja), **Input Suara** (sebutkan transaksi Anda dalam Bahasa Indonesia), **Asisten Keuangan AI** (obrolan santai, Audit keuangan, hingga *Roasting* pengeluaran dengan dukungan BYOK Gemini/Claude), **Pengingat Notifikasi Kustom**, **Import CSV**, serta integrasi **WhatsApp Bot (`duwitku-bot`)**.

### 1.2 Peran Pengguna & Hak Akses
| Peran Pengguna | Cara Menggunakan | Fitur yang Dapat Diakses |
|----------------|------------------|--------------------------|
| **Pengguna Aplikasi Mobile (`ACT-01`)** | Melalui aplikasi Android / iOS | Masuk/Daftar & Lupa Kata Sandi, Beranda, Transaksi, Import CSV, Export CSV/PDF, Multi-Dompet, Transfer & Riwayat Transfer, Grup Dompet, Anggaran, Analitik, Pindai Struk, Input Suara, Asisten AI (Audit/Roasting/BYOK), Pengingat Kustom, Profil & Tema |
| **Pengguna WhatsApp Bot (`ACT-02`)** | Melalui chat WhatsApp setelah nomor terhubung | Mencatat pemasukan & pengeluaran dengan kalimat santai yang otomatis masuk ke aplikasi Duwitku |

### 1.3 Prasyarat Perangkat & Akses
- **Perangkat**: Ponsel Android (API 23+) atau iOS.
- **Koneksi Internet**: Diperlukan untuk masuk, menyimpan, menyinkronkan data lintas perangkat, dan menggunakan fitur AI.
- **Izin Perangkat**:
  - **Kamera & Galeri** — untuk fitur **Pindai Struk**.
  - **Mikrofon & Pengenalan Suara** — untuk fitur **Input Suara**.
  - **Notifikasi** — untuk fitur **Pengingat Kustom**.

---

## 2. Memulai Penggunaan (Getting Started)

### 2.1 Mendaftar, Masuk & Lupa Kata Sandi
1. Buka aplikasi **Duwitku** di ponsel Anda.
2. Pada halaman **Masuk**, pilih salah satu metode:
   - **Email & Kata Sandi**: Masukkan email aktif dan kata sandi (minimal 6 karakter), lalu tekan **Masuk**. Jika belum punya akun, tekan **Daftar Sekarang**, lengkapi email, kata sandi, dan konfirmasi kata sandi, lalu periksa email Anda untuk verifikasi.
   - **Masuk dengan Google**: Tekan tombol **Google** dan pilih akun Google Anda.
   - **Lupa Kata Sandi**: Tekan **Lupa kata sandi?** di halaman Masuk, masukkan email terdaftar Anda, lalu tekan tombol kirim tautan reset dan ikuti instruksi di email Anda.
3. Jika Anda baru pertama kali masuk, aplikasi akan menampilkan halaman **Hubungkan WhatsApp**:
   - Masukkan nomor WhatsApp aktif Anda (contoh: `081234567890`). Aplikasi otomatis mengubahnya menjadi format internasional (`6281234567890`).
   - Tekan **Simpan & Lanjutkan** (atau tekan **Lewati untuk sekarang** jika ingin mengisinya nanti di menu Profil).

> **Tips Keamanan**: Jangan bagikan kata sandi Anda kepada siapa pun. Gunakan fitur **Keluar** di halaman Profil jika berpindah perangkat atau akun.

### 2.2 Mengenal Antarmuka Utama

![Tampilan Beranda Duwitku](../assets/screenshots/dashboard.jpg)

| Area Layar | Lokasi | Fungsi Utama |
|------------|--------|--------------|
| **Beranda** | Tab ke-1 (kiri) | Ringkasan total aset, pengeluaran, pemasukan, grafik 7 hari terakhir, tombol cepat **Asisten AI**, dan transaksi terkini |
| **Transaksi** | Tab ke-2 | Seluruh riwayat transaksi, pencarian, filter lanjutan, ubah/hapus, **Import CSV**, dan export CSV/PDF |
| **Keuangan** | Tab ke-3 | Pusat keuangan berisi 3 sub-tab: **Analitik**, **Anggaran**, dan **Dompet** |
| **Profil** | Tab ke-4 (kanan) | Pengaturan akun, nomor WhatsApp, dompet utama, kelola kategori, **Pengingat Kustom**, **Import CSV**, **Tema**, versi aplikasi dinamis, dan keluar |
| **Tombol Tambah (`+`)** | Tengah bawah | Membuka pilihan cepat: **Catat Manual**, **Pindai Struk (AI)**, **Input Suara (AI)**, **Transfer Dompet**, dan **Asisten & Audit AI** |

---

## 3. Panduan Fitur Utama (Langkah demi Langkah)

### 3.1 Memantau Beranda & Privasi Saldo
**Tujuan**: Melihat kondisi keuangan bulan ini dengan cepat sambil menjaga privasi nominal saat berada di tempat umum.

![Ringkasan & Grafik Analitik](../assets/screenshots/smart-overview.jpg)

1. Buka tab **Beranda**.
2. Gunakan tanda panah kiri (`<`) dan kanan (`>`) di atas kartu hijau untuk berpindah bulan.
3. Tekan ikon **mata** di pojok kanan atas kartu ringkasan untuk menyembunyikan atau menampilkan nominal saldo (`Rp ********`).
4. Lihat perbandingan persentase pengeluaran dibanding bulan sebelumnya, grafik **Aktivitas 7 Hari Terakhir**, dan bagian **Transaksi Terkini**.
5. Tekan ikon **bintang (`Asisten AI`)** di kanan atas untuk langsung berdiskusi atau mengaudit keuangan Anda.
6. Tekan **Lihat semua** untuk langsung menuju riwayat lengkap di tab **Transaksi**.

### 3.2 Mencatat, Mengubah, dan Menghapus Transaksi Manual
**Tujuan**: Mencatat pemasukan atau pengeluaran harian secara rapi ke dompet dan kategori yang tepat.

1. Tekan tombol **`+`** di bagian tengah bawah, lalu pilih **Catat Manual**.
2. Pilih tipe transaksi: **Pengeluaran** atau **Pemasukan**.
3. Masukkan **Nominal** (harus lebih besar dari `0`).
4. Pilih **Dompet** (secara otomatis memilih dompet utama Anda bila sudah diatur).
5. Pilih **Kategori** yang sesuai (tekan **Lihat Semua** bila kategori yang dicari belum muncul).
6. Sesuaikan **Tanggal**, **Waktu**, dan tambahkan **Deskripsi** (opsional).
7. Tekan **Simpan** (tunggu hingga muncul notifikasi berhasil).
8. **Untuk Mengubah**: Buka tab **Transaksi**, geser kartu transaksi ke **kanan**, lalu tekan **Ubah**.
9. **Untuk Menghapus**: Geser kartu transaksi ke **kiri**, tekan **Hapus**, lalu konfirmasi pada kotak dialog yang muncul.

> **Catatan**: Jika Anda mengganti tipe transaksi (*Pengeluaran ↔ Pemasukan*) saat mengubah transaksi, pastikan memilih ulang kategori yang sesuai dengan tipe baru.

### 3.3 Mencari, Memfilter, Mengimpor CSV, dan Mengekspor Laporan
**Tujuan**: Menemukan transaksi tertentu, memindahkan data dari aplikasi lain, dan mengunduh laporan siap arsip.

![Daftar Transaksi](../assets/screenshots/transaction.jpg)
![Filter Transaksi](../assets/screenshots/filter.jpg)
![Contoh Export Laporan](../assets/screenshots/export.jpg)

1. Buka tab **Transaksi**.
2. **Pencarian cepat**: Ketik nama deskripsi atau kategori pada kotak **Cari transaksi...**.
3. **Filter lanjutan**: Tekan ikon **filter** untuk menyaring rentang tanggal, tipe transaksi, kategori, dan rentang nominal. Tekan **Terapkan Filter** atau **Reset**.
4. **Export laporan**: Tekan ikon **unduh** di pojok kanan atas, lalu pilih **Export CSV** atau **Export PDF** (hanya memproses transaksi sesuai filter aktif).
5. **Import CSV** *(pindah data dari Excel / aplikasi keuangan lain)*:
   - Buka **Transaksi → ikon Import** (atau **Profil → Import CSV**).
   - Pilih **Pilih File .CSV** atau **Tempel Teks** CSV Anda (mendukung pemisah `,`, `;`, maupun tab).
   - Tentukan **Dompet Default** serta kategori default, atau buka **Sesuaikan Pemetaan Kolom** bila nama kolom berbeda.
   - Periksa ringkasan baris valid & dilewati beserta pratinjau transaksi, lalu tekan **Import Transaksi**.

### 3.4 Mencatat Cepat dengan Pindai Struk (Kamera / Galeri)
1. Tekan tombol **`+`** → pilih **Pindai Struk (AI)**.
2. Izinkan akses kamera saat pertama kali digunakan (atau tekan ikon **galeri** untuk memilih foto struk).
3. Potret struk dengan pencahayaan cukup, periksa pada layar **Pratinjau**, lalu tekan **Gunakan Foto**.
4. Tunggu analisis AI selesai, periksa tiap item pada layar **Batch Review**, pilih dompet & waktu, lalu tekan **Simpan**.

### 3.5 Mencatat Cepat dengan Input Suara
1. Tekan tombol **`+`** → pilih **Input Suara (AI)**.
2. Tekan ikon **mikrofon** dan ucapkan transaksi secara natural (misal: *"Beli nasi goreng dua puluh lima ribu pakai GoPay"*).
3. Tekan **stop**, lalu tekan **Proses Transaksi**.
4. Periksa seluruh item di layar **Batch Review**, lalu tekan **Simpan**.

### 3.6 Asisten Keuangan AI (Chat, Audit, Roasting & BYOK)
**Tujuan**: Mencatat transaksi dari obrolan, meminta audit mendalam atas arus kas/anggaran, atau mendapatkan *roasting* santai agar lebih disiplin finansial.

1. Buka melalui tombol **`+` → Asisten & Audit AI** atau ikon bintang di pojok kanan atas **Beranda**.
2. Pilih mode persona di bagian atas layar:
   - **Asisten**: Ramah dan ringkas untuk tanya jawab & mencatat transaksi via chat.
   - **Audit**: Analisis tajam berbasis angka (arus kas bersih, rasio tabungan, pos terbesar, status anggaran, & 3 langkah hemat).
   - **Roasting**: Sindiran jenaka namun sopan atas kebiasaan belanja Anda.
3. Anda dapat langsung mengetuk salah satu pertanyaan pemula atau mengetik pesan sendiri.
4. Jika pesan Anda mengandung transaksi baru, AI akan menampilkan tombol **Review & Simpan** untuk langsung masuk ke layar **Batch Review**.
5. **Menggunakan API Key Pribadi (BYOK Gemini / Claude)**:
   - Tekan ikon **pengaturan** di pojok kanan atas Asisten AI.
   - Pilih **Duwitku Cloud (Gemini)**, **Gemini (BYOK)**, atau **Claude (BYOK)**.
   - Masukkan API key pribadi Anda, pilih model yang diinginkan, lalu tekan **Simpan Key**. Key disimpan terenkripsi langsung di perangkat (*Keystore/Keychain*) dan tidak pernah dikirim ke server Duwitku.
   - Gunakan sakelar **Sertakan Ringkasan Keuangan Saya** untuk mengatur apakah AI boleh membaca ringkasan aset/arus kas/anggaran & 15 transaksi terbaru (tanpa email atau nomor WA).

### 3.7 Mengelola Multi-Dompet, Transfer Dana, Riwayat Transfer & Grup Dompet
![Multi-Wallet Duwitku](../assets/screenshots/multi-wallet.jpg)

1. Buka tab **Keuangan** → sub-tab **Dompet**.
2. **Tambah / Ubah Dompet**: Tekan **Tambah Dompet Baru**, isi nama, tipe, dan saldo awal. Geser kartu dompet ke kanan/kiri untuk mengubah atau menghapus.
3. **Transfer Dana Antar Dompet**: Tekan **Transfer**, pilih dompet asal & tujuan (tidak boleh sama), isi nominal & catatan opsional, lalu konfirmasi transfer atomik.
4. **Riwayat Transfer**: Tekan tombol **Riwayat** di kartu dompet atau AppBar Transfer untuk melihat daftar seluruh perpindahan saldo antar dompet.
5. **Grup Dompet**: Tekan **Grup Dompet** untuk memantau jumlah saldo gabungan dari beberapa dompet sekaligus.

### 3.8 Merencanakan Anggaran Bulanan (Budgeting)
![Budget Planning Duwitku](../assets/screenshots/budget.jpg)

1. Buka tab **Keuangan** → sub-tab **Anggaran**.
2. Pilih bulan dengan panah kiri/kanan. Badge sisa hari bulan berjalan dihitung berdasarkan tanggal kalender lokal.
3. Tambah anggaran baru untuk kategori pengeluaran (> `0`) dan pantau status **Aman**, **Waspada**, atau **Melebihi Batas**.

### 3.9 Membaca Analitik Keuangan
![Grafik Analitik Duwitku](../assets/screenshots/chart.jpg)

1. Buka tab **Keuangan** → sub-tab **Analitik**.
2. Pilih bulan dan tampilan **Harian** atau **Mingguan** untuk meninjau arus kas, grafik perbandingan, diagram donut kategori, transaksi terbesar, rata-rata harian, dan *no-spend days*.

### 3.10 Profil, Tema, Pengingat Notifikasi Kustom & WhatsApp Bot
![Halaman Profil Duwitku](../assets/screenshots/profile.jpg)
![Kelola Kategori Duwitku](../assets/screenshots/category.jpg)

1. Buka tab **Profil**.
2. **Informasi Pribadi**: Perbarui nama, nomor WhatsApp (`628...`), dan dompet utama.
3. **Kelola Kategori**: Tambah/ubah/hapus kategori kustom (kategori bawaan bersifat *read-only*).
4. **Tema & Privasi**: Pilih mode **Sistem / Terang / Gelap** dan atur sakelar **Sembunyikan Saldo**.
5. **Pengingat Kustom**: Buka **Pengingat Kustom** untuk membuat banyak jadwal notifikasi dengan judul/pesan sendiri, pilihan jam, dan hari berulang sesuai zona waktu lokal perangkat (termasuk tombol **Tes** notifikasi).
6. **WhatsApp Bot (`duwitku-bot`)**: Setelah nomor WA tersimpan, kirim chat transaksi seperti *"Mie ayam 15000, bensin 50k"* atau *"duwitku Gajian 5000000"*.
7. **Versi Aplikasi**: Footer Profil otomatis menampilkan versi aplikasi aktual yang terpasang.

---

## 4. Alur Kerja Harian & Bulanan yang Disarankan

1. **Saat Bertransaksi (Harian)**: Catat cepat menggunakan tombol **`+`** (manual, foto struk, suara, chat AI) atau kirim chat ke `duwitku-bot`.
2. **Malam Hari**: Biarkan **Pengingat Kustom** mengingatkan Anda pukul 20:00 untuk mengecek ringkasan harian di tab **Beranda**.
3. **Awal Bulan**: Atur batas pengeluaran di **Keuangan → Anggaran**.
4. **Akhir Bulan**: Gunakan **Asisten AI (mode Audit atau Roasting)** untuk evaluasi cepat, cek **Analitik**, lalu export **PDF/CSV** dari tab **Transaksi**.

---

## 5. Pesan Error & Pemecahan Masalah (Troubleshooting)

| Pesan Error / Gejala di Layar | Kemungkinan Penyebab | Solusi Praktis |
|-------------------------------|----------------------|----------------|
| `"Jumlah tidak boleh nol"` | Nominal transaksi/transfer kosong atau bernilai `0` | Isi angka positif lebih dari `0` |
| `"Silakan pilih kategori"` / `"Silakan pilih dompet"` | Kategori atau dompet belum dipilih saat menyimpan | Pilih salah satu opsi kategori dan dompet sebelum menekan Simpan |
| `"Saldo dompet tidak mencukupi"` | Nominal transfer lebih besar dari saldo dompet asal | Kurangi nominal transfer atau periksa kembali saldo dompet asal |
| `"Dompet asal dan tujuan tidak boleh sama"` | Kedua dropdown transfer memilih dompet yang sama | Pilih dua dompet yang berbeda |
| `"API key Gemini/Claude tidak valid"` | API key BYOK salah, dicabut, atau belum diisi | Buka **Asisten AI → Pengaturan Provider**, periksa & simpan ulang API key |
| `"Izin kamera ditolak secara permanen"` | Izin kamera pernah ditolak permanen | Buka **Pengaturan HP → Aplikasi → Duwitku → Izin**, aktifkan Kamera |
| `"Fitur suara tidak tersedia"` | Layanan speech atau izin mikrofon belum aktif | Aktifkan izin Mikrofon & Google Speech Recognition di pengaturan HP |
| Notifikasi pengingat tidak muncul | Izin notifikasi perangkat nonaktif atau mode hemat baterai | Aktifkan izin Notifikasi untuk Duwitku & coba tombol **Tes** |
| Transaksi dari WhatsApp tidak muncul | Nomor WA di profil belum diisi atau format tidak cocok | Buka **Profil → Informasi Pribadi**, simpan ulang nomor WA, lalu *pull-to-refresh* |

---

## 6. Pertanyaan yang Sering Diajukan (FAQ)

- **T: Apakah data keuangan saya bisa dilihat pengguna lain?**  
  **J**: Tidak. Setiap akun dilindungi autentikasi dan *Row Level Security* (RLS) sehingga hanya Anda yang dapat mengakses data Anda sendiri.
- **T: Apakah API key BYOK Gemini/Claude saya dikirim ke server Duwitku?**  
  **J**: Tidak. API key BYOK disimpan terenkripsi di perangkat (*Keystore/Keychain*) dan langsung digunakan saat perangkat memanggil API Google Gemini atau Anthropic Claude.
- **T: Format file apa yang didukung Export & Import?**  
  **J**: Export mendukung **CSV** dan **PDF**. Import mendukung file **CSV / TXT** (pemisah `,`, `;`, atau tab) maupun teks CSV yang ditempel langsung.
- **T: Apakah transaksi yang dihapus bisa dikembalikan?**  
  **J**: Tidak. Transaksi yang dikonfirmasi hapus akan dihapus permanen dan saldo dompet dikembalikan secara atomik oleh server.

---

## 7. Glosarium & Dukungan Teknis

### 7.1 Glosarium Istilah
- **Total Aset**: Jumlah gabungan saldo seluruh dompet Anda yang berstatus **aktif**.
- **Anggaran (Budget)**: Batas pengeluaran bulanan yang Anda tetapkan untuk suatu kategori tertentu.
- **BYOK (Bring Your Own Key)**: Fitur menggunakan API key pribadi (Gemini / Claude) langsung dari perangkat Anda.
- **Pindai Struk (OCR)**: Teknologi membaca teks dan harga dari foto struk belanja menjadi item transaksi otomatis.
- **No-Spend Days**: Jumlah hari dalam satu bulan ketika Anda tidak mencatat pengeluaran sama sekali.

### 7.2 Bantuan & Laporan Bug
- **Laporan Bug & Saran Fitur**: [GitHub Issues FadhilAlif/duwitku](https://github.com/FadhilAlif/duwitku/issues)
- **Informasi WhatsApp Bot**: [GitHub FadhilAlif/duwitku-bot](https://github.com/FadhilAlif/duwitku-bot)
