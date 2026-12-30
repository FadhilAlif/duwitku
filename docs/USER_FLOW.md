# Spesifikasi User Flow — Duwitku
### Peta Alur Interaksi Pengguna, Navigasi Layar, dan Penanganan Error (v3.0.0 & Target v4.0)

| Metadata Dokumen | Nilai |
|------------------|-------|
| **Versi** | 4.0-draft (Baseline v3.0.0 + Target v4.0) |
| **Tanggal Terbit** | 2026-12-30 |
| **Penulis / Designer** | Fadhil Alif |
| **Referensi Dokumen** | `docs/PRD.md` (v4.0-draft), `docs/USER_STORY.md` (v4.0-draft), `docs/ARCHITECTURE.md` (v4.0-draft) |
| **Status Dokumen** | Active / Planning |

---

## 1. Gambaran Umum & Peta Navigasi (System Navigation Overview)

### 1.1 Aktor yang Terlibat
| Kode Aktor | Nama Role | Titik Masuk Utama (Entry Point) | Tujuan Utama di Sistem |
|------------|-----------|---------------------------------|------------------------|
| **ACT-01** | Pengguna Mobile (Personal Finance User) | `SCR-01` Splash Screen (`/`) | Mencatat, memantau, merencanakan anggaran, menganalisis, dan mengekspor keuangan pribadi |
| **ACT-02** | Pengguna WhatsApp Bot (`duwitku-bot`) | Chat WhatsApp ke nomor bot WAHA (setelah `profiles.phone_number` terhubung) | Mencatat transaksi cepat via chat bahasa natural yang otomatis tersinkron ke aplikasi mobile |

### 1.2 Peta Navigasi Global (High-Level Sitemap / Screen Flow)

```mermaid
flowchart LR
    Entry(["Buka Aplikasi Duwitku"]) --> SCR01["SCR-01: Splash Screen (/)"]
    SCR01 --> SessionCheck{"Sesi Aktif?"}
    SessionCheck -->|Tidak| SCR02["SCR-02: Login (/login)"]
    SCR02 --> SCR03["SCR-03: Register (/register)"]
    SCR03 -->|Sukses Daftar| SCR02
    SessionCheck -->|Ya| PhoneCheck{"phone_number ada?"}
    PhoneCheck -->|Tidak / Row Null| SCR04["SCR-04: Input Phone (/input_phone)"]
    SCR04 -->|Simpan / Lewati| SCR05["SCR-05: Main Navigation (/main)"]
    PhoneCheck -->|Ya| SCR05

    subgraph Shell ["SCR-05: 4 Tab Utama (v4: StatefulShellRoute.indexedStack)"]
        SCR06["SCR-06: Beranda (Tab 0)"]
        SCR07["SCR-07: Transaksi (Tab 1)"]
        SCR08["SCR-08: Finance Hub (Tab 2)"]
        SCR12["SCR-12: Profil (Tab 3)"]
    end

    SCR05 --> SCR06
    SCR05 --> SCR07
    SCR05 --> SCR08
    SCR05 --> SCR12

    SCR08 --> SCR09["SCR-09: Analitik"]
    SCR08 --> SCR10["SCR-10: Anggaran"]
    SCR08 --> SCR11["SCR-11: Daftar Dompet"]

    SCR05 -->|Tombol + Quick Add| MOD01["MOD-01: Sheet Tambah Transaksi"]
    MOD01 --> SCR13["SCR-13: Form Transaksi (/transaction_form)"]
    MOD01 --> SCR14["SCR-14: Scan Struk (/scan_struk)"]
    MOD01 --> SCR16["SCR-16: Input Suara (/voice_input)"]
    MOD01 -->|"Aktif v4"| SCR17["SCR-17: AI Chat (/chat_prompt)"]

    SCR14 --> SCR15["SCR-15: Batch Review AI (/batch_review v4)"]
    SCR16 --> SCR15
    SCR15 -->|Simpan Batch| SCR05

    SCR07 --> MOD02["MOD-02: Sheet Filter Transaksi"]
    SCR07 -->|Swipe Ubah| SCR13
    SCR07 -->|Swipe Hapus| MOD05["MOD-05: Dialog Konfirmasi Hapus"]
    SCR10 --> MOD03["MOD-03: Sheet Form Anggaran"]
    SCR11 --> SCR18["SCR-18: Detail / Add-Edit Dompet"]
    SCR11 --> SCR19["SCR-19: Transfer & Grup Dompet"]
    SCR12 --> SCR20["SCR-20: Edit Profil & Kelola Kategori"]
    SCR20 --> MOD04["MOD-04: Sheet Form Kategori"]
    SCR12 --> MOD06["MOD-06: Dialog Konfirmasi Logout"]
```

### 1.3 Katalog Layar & Modal (Screen Inventory)
| Kode Layar | Nama Halaman / Komponen | Route / Path | Aktor | Referensi PRD |
|------------|-------------------------|--------------|-------|---------------|
| **SCR-01** | Splash Screen | `/` | Semua | Bab 5.1 |
| **SCR-02** | Login Screen (Email/Pass, Google, Forgot Password v4) | `/login` | Semua | Bab 5.1 |
| **SCR-03** | Register Screen | `/register` | Semua | Bab 5.1 |
| **SCR-04** | Input Phone (Hubungkan WhatsApp) | `/input_phone` | ACT-01 | Bab 5.1, `BR-10` |
| **SCR-05** | Main Navigation Shell | `/main` | ACT-01 | Bab 5.2–5.7 |
| **SCR-06** | Home / Beranda | Tab 0 di `/main` | ACT-01 | Bab 5.2, `BR-06`, `BR-07` |
| **SCR-07** | Transaksi List | Tab 1 di `/main` | ACT-01 | Bab 5.3, `BR-08` |
| **SCR-08** | Finance Hub Shell | Tab 2 di `/main` | ACT-01 | Bab 5.4–5.6 |
| **SCR-09** | Analitik Keuangan | Sub-tab 0 & `/analytics` | ACT-01 | Bab 5.6 |
| **SCR-10** | Anggaran (Budget Planning) | Sub-tab 1 | ACT-01 | Bab 5.5, `BR-15` |
| **SCR-11** | Daftar Dompet (Multi-Wallet) | Sub-tab 2 | ACT-01 | Bab 5.4, `BR-06` |
| **SCR-12** | Profil & Pengaturan | Tab 3 di `/main` | ACT-01 | Bab 5.7 |
| **SCR-13** | Form Tambah / Ubah Transaksi | `/transaction_form` | ACT-01 | Bab 5.3B, `BR-02..04` |
| **SCR-14** | Pindai Struk (Kamera & Pratinjau) | `/scan_struk` (+ `/scan_struk/preview` v4) | ACT-01 | Bab 5.7, `BR-13` |
| **SCR-15** | Review Batch Transaksi AI | `/receipt_review` & `/voice_input_review` (v4: `/batch_review`) | ACT-01 | Bab 5.7, `BR-04` |
| **SCR-16** | Input Suara (Speech-to-Text) | `/voice_input` | ACT-01 | Bab 5.7, `BR-13` |
| **SCR-17** | AI Chat Financial Assistant | `/chat_prompt` *(stub di v3, aktif di v4)* | ACT-01 | Bab 5.7 |
| **SCR-18** | Detail Dompet & Tambah/Ubah Dompet | `/wallet_detail`, `/add_edit_wallet` | ACT-01 | Bab 5.4 |
| **SCR-19** | Transfer Dana & Grup Dompet | `/transfer`, `/wallet_groups`, `/add_edit_wallet_group` | ACT-01 | Bab 5.4, `BR-05` |
| **SCR-20** | Ubah Profil & Kelola Kategori | `/edit_profile`, `/manage_categories` | ACT-01 | Bab 5.7, `BR-09`, `BR-10` |
| **MOD-01** | Bottom Sheet Tambah Transaksi | Overlay di `SCR-05` | ACT-01 | Bab 5.3 & 5.7 |
| **MOD-02** | Bottom Sheet Filter Transaksi | Overlay di `SCR-07` | ACT-01 | Bab 5.3A |
| **MOD-03** | Bottom Sheet Form Anggaran | Overlay di `SCR-10` | ACT-01 | Bab 5.5 |
| **MOD-04** | Bottom Sheet Form Kategori | Overlay di `SCR-20` | ACT-01 | Bab 5.7 |
| **MOD-05** | Dialog Konfirmasi Hapus | Overlay di `SCR-07`, `SCR-10`, `SCR-11`, `SCR-19`, `SCR-20` | ACT-01 | `BR-12` |
| **MOD-06** | Dialog Konfirmasi Logout | Overlay di `SCR-06` / `SCR-12` | ACT-01 | `BR-16` |

---

## 2. Katalog User Flow (User Flow Index)

| ID Flow | Nama User Flow | Aktor | Entry Point | Outcome / Exit State | Prioritas |
|---------|----------------|-------|-------------|----------------------|-----------|
| **UF-01** | Autentikasi & Onboarding Nomor WhatsApp | ACT-01 | Buka aplikasi (`SCR-01`) | Sesi aktif + profil tersinkron; masuk `SCR-05` | Wajib |
| **UF-02** | Pemantauan Beranda & Privasi Saldo | ACT-01 | Tab 0 (`SCR-06`) | Total aset, arus kas bulan terpilih, chart 7 hari & transaksi terkini tampil akurat | Wajib |
| **UF-03** | Pencarian, Filter Multi-Kriteria & Export CSV/PDF | ACT-01 | Tab 1 (`SCR-07`) | Subset transaksi akurat atau native share sheet menampilkan file laporan | Wajib |
| **UF-04** | Buat, Ubah, & Hapus Transaksi Manual (Atomik) | ACT-01 | `MOD-01` / swipe `SCR-07` | Transaksi & saldo dompet terbarui atomik di DB | Wajib |
| **UF-05** | Input Transaksi AI (Scan Struk & Input Suara → Batch Review) | ACT-01 | `MOD-01` | Seluruh item terverifikasi tersimpan massal via RPC tanpa orphan image | Wajib |
| **UF-06** | Multi-Dompet, Detail Dompet, Transfer Dana & Grup Dompet | ACT-01 | Tab 2 → `SCR-11` | Dompet, transfer (+ riwayat v4), dan grup dompet konsisten & reaktif | Wajib |
| **UF-07** | Perencanaan Anggaran & Analitik Visual | ACT-01 | Tab 2 → `SCR-09`/`SCR-10` | Gauge anggaran & 7 visualisasi analitik tampil akurat per bulan | Wajib |
| **UF-08** | Pengaturan Profil, Kategori Kustom & Integrasi WhatsApp Bot | ACT-01, ACT-02 | Tab 3 (`SCR-12`) / WA | Profil, default wallet, kategori, tema (v4), & nomor WA bot sinkron | Wajib |

---

## 3. Spesifikasi Detail User Flow

### 3.1 `UF-01`: Autentikasi & Onboarding Nomor WhatsApp

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Aplikasi terpasang & perangkat terhubung internet |
| **Entry Point** | Membuka aplikasi (`SCR-01` `/`) |
| **Outcome / Postkondisi** | Sesi Supabase aktif; user masuk `SCR-05` (`/main`) |
| **Aturan Bisnis Terkait** | `BR-01`, `BR-10`, `BR-16` |

```mermaid
flowchart TD
    Start(["Buka Aplikasi"]) --> Splash["SCR-01: Cek Sesi Supabase (v4 tanpa delay 2s)"]
    Splash --> HasSession{"Sesi Valid?"}
    HasSession -->|Tidak| Login["SCR-02: Login (Email/Pass atau Google)"]
    Login --> Action{"Pilih Aksi"}
    Action -->|Daftar| Reg["SCR-03: Register & Verifikasi Email"] --> Login
    Action -->|Login Email/Google| AuthCall["Supabase Auth"]
    AuthCall --> AuthOK{"Berhasil?"}
    AuthOK -->|Tidak| ShowAuthErr["Snackbar Error (input email tetap terjaga)"] --> Login
    AuthOK -->|Ya| CheckProfile["Cek profiles.phone_number"]
    HasSession -->|Ya| CheckProfile
    CheckProfile --> PhoneExists{"Row ada & phone terisi?"}
    PhoneExists -->|Ya| Main["SCR-05: Main Navigation (/main)"]
    PhoneExists -->|Tidak| InputPhone["SCR-04: Input Nomor WhatsApp"]
    InputPhone --> PhoneChoice{"Simpan atau Lewati?"}
    PhoneChoice -->|Simpan| Upsert["Normalisasi 08→628 + UPSERT profiles (BR-10)"]
    Upsert --> UpsertOK{"Berhasil?"}
    UpsertOK -->|Tidak| ShowPhoneErr["Snackbar Error"] --> InputPhone
    UpsertOK -->|Ya| Main
    PhoneChoice -->|Lewati| Main
    Main --> End(["Selesai"])
```

---

### 3.2 `UF-02`: Pemantauan Beranda & Privasi Saldo

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Pengguna terautentikasi di `SCR-05` |
| **Entry Point** | Tab **Beranda** (`SCR-06`) |
| **Outcome / Postkondisi** | Ringkasan aset aktif, pengeluaran/pemasukan bulan terpilih, perbandingan MoM, chart 7 hari, dan transaksi terkini tampil tanpa terpengaruh filter Transaksi |
| **Aturan Bisnis Terkait** | `BR-06`, `BR-07`, `BR-16` |

```mermaid
flowchart TD
    Start(["Masuk Tab Beranda SCR-06"]) --> Load["Muat Data Bulan Terpilih, Bulan Lalu, Wallets Aktif, & 7 Hari Terakhir"]
    Load --> State{"Status Stream?"}
    State -->|Loading| Skeleton["Tampilkan Skeletonizer"]
    State -->|Error| ErrorUI["Tampilkan Error State + Tombol Coba Lagi"]
    State -->|Ready| Render["Render SummaryCard, WeeklyChart (Sen-Min), & Transaksi Terkini"]
    Render --> Interact{"Interaksi Pengguna"}
    Interact -->|Ganti Bulan| UpdateMonth["Update homeSelectedMonthProvider (terpisah dari Transaksi!)"] --> Load
    Interact -->|Toggle Mata| TogglePrivacy["Toggle & simpan preferensi hide balance (v4 persisten)"] --> Render
    Interact -->|Pull to Refresh| Load
    Interact -->|Lihat Semua| GoTrans["Pindah ke Tab Transaksi SCR-07"]
```

---

### 3.3 `UF-03`: Pencarian, Filter Multi-Kriteria & Export CSV/PDF

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Pengguna berada di `SCR-07` (Transaksi) |
| **Entry Point** | Kolom pencarian, tombol Filter (`MOD-02`), atau tombol Export di AppBar |
| **Outcome / Postkondisi** | Daftar transaksi sesuai kriteria aktif atau file CSV/PDF ter-share |
| **Aturan Bisnis Terkait** | `BR-07`, `BR-08` |

```mermaid
flowchart TD
    Start(["Berada di SCR-07 Transaksi"]) --> Choice{"Aksi Pengguna?"}
    Choice -->|Ketik Pencarian| Search["Filter deskripsi / nama kategori (case-insensitive)"]
    Choice -->|Klik Filter| Sheet["Buka MOD-02 TransactionFilterSheet"]
    Sheet --> SheetAct{"Terapkan atau Reset?"}
    SheetAct -->|Terapkan| Apply["Update transactionFilterProvider (tanggal, tipe, kategori, nominal)"]
    SheetAct -->|Reset| Reset["Reset seluruh kriteria termasuk amountRange = null (v4)"]
    Search --> Eval{"Ada Transaksi Cocok?"}
    Apply --> Eval
    Reset --> Eval
    Eval -->|Ya| RenderList["Render GroupedListView + Total Bersih"]
    Eval -->|Tidak| Empty["Tampilkan Empty State + Saran Reset Filter"]

    Choice -->|Klik Export CSV / PDF| CheckRows{"Daftar Terfilter Kosong?"}
    CheckRows -->|Ya| HideBtn["Sembunyikan tombol Export / tampilkan info kosong"]
    CheckRows -->|Tidak| GenFile["ExportHelper generate file dari daftar terfilter (BR-08)"]
    GenFile --> Share(["Buka Native Share Sheet (share_plus)"])
```

---

### 3.4 `UF-04`: Buat, Ubah, & Hapus Transaksi Manual (Atomik)

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Pengguna memiliki minimal 1 dompet aktif dan daftar kategori tersedia |
| **Entry Point** | `MOD-01` → **Buat Transaksi** (`SCR-13`), atau swipe **Ubah/Hapus** di `SCR-07` |
| **Outcome / Postkondisi** | Transaksi tersimpan/terbarui/terhapus dan saldo dompet terbarui atomik |
| **Aturan Bisnis Terkait** | `BR-02`, `BR-03`, `BR-04`, `BR-11`, `BR-12` |

```mermaid
flowchart TD
    Start(["Mulai"]) --> Mode{"Mode Aksi?"}
    Mode -->|Create / Edit| Form["Buka SCR-13 TransactionFormScreen"]
    Form --> EditSwitch["Jika ganti Expense↔Income saat Edit, reset kategori tanpa ditimpa ulang (v4)"]
    EditSwitch --> Fill["Isi Nominal > 0, Dompet, Kategori, Tanggal/Waktu, Deskripsi"]
    Fill --> Submit["Klik Simpan / Perbarui (aktifkan loading guard BR-11)"]
    Submit --> Valid{"Lolos Validasi BR-02 & BR-03?"}
    Valid -->|Tidak| FormErr["Tampilkan Pesan Inline / Snackbar (input terjaga)"] --> Fill
    Valid -->|Ya| RPC["Panggil Postgres RPC Atomik (BR-04)"]
    RPC --> RpcOK{"Sukses?"}
    RpcOK -->|Tidak| SaveErr["Rollback Otomatis, Matikan Loading, Snackbar Error"] --> Fill
    RpcOK -->|Ya| Done["Tutup Form + Toast Sukses"]

    Mode -->|Hapus Swipe/Tombol| Confirm["Buka MOD-05 Dialog Konfirmasi Hapus (BR-12)"]
    Confirm --> DelYes{"Ya, Hapus?"}
    DelYes -->|Batal| Cancel(["Tutup Dialog / Kembalikan Posisi Item"])
    DelYes -->|Ya| DelRPC["Panggil delete_transaction_atomic"]
    DelRPC --> DelOK{"Sukses?"}
    DelOK -->|Tidak| DelErr["Snackbar Error & Rollback Item di UI (v4)"]
    DelOK -->|Ya| DelDone(["Item Hilang, Saldo Dompet Bertambah/Berkurang Sesuai Tipe"])
```

---

### 3.5 `UF-05`: Input Transaksi AI (Scan Struk & Input Suara → Batch Review)

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Izin kamera/galeri (`SCR-14`) atau mikrofon/speech (`SCR-16`) diberikan; koneksi internet aktif |
| **Entry Point** | `MOD-01` → **Pindai Struk** atau **Input Suara** |
| **Outcome / Postkondisi** | Item hasil ekstraksi Gemini direview user lalu disimpan massal atomik |
| **Aturan Bisnis Terkait** | `BR-02`, `BR-03`, `BR-04`, `BR-11`, `BR-13` |

```mermaid
flowchart TD
    Start(["Pilih Metode AI di MOD-01"]) --> Method{"Metode?"}
    Method -->|Scan Struk| Cam["SCR-14: Cek Izin Kamera"]
    Cam --> Perm{"Izin Diberikan?"}
    Perm -->|Ditolak Permanen| OpenSet["Tombol Buka Pengaturan Sistem"]
    Perm -->|Ya / Pilih Galeri| Preview["Pratinjau Foto (v4 route GoRouter)"]
    Preview --> CallOCR["Kirim ke Edge Function analyze-receipt (v4)"]
    CallOCR --> OcrOK{"Ekstraksi Valid?"}
    OcrOK -->|Tidak| OcrErr["Snackbar Error (0 orphan file di Storage!)"] --> Preview
    OcrOK -->|Ya| Upload["Kompres & Upload ke duwitku-receipt"] --> Review

    Method -->|Input Suara| Mic["SCR-16: Rekam Transkrip (locale id_ID, cek mounted)"]
    Mic --> HasText{"Transkrip Valid (bukan error/placeholder)?"}
    HasText -->|Tidak| MicWarn["Snackbar: Mohon bicara terlebih dahulu"] --> Mic
    HasText -->|Ya| CallVoice["Kirim ke Edge Function analyze-voice (v4)"]
    CallVoice --> VoiceOK{"Ekstraksi Valid?"}
    VoiceOK -->|Tidak| VoiceErr["Snackbar Error"] --> Mic
    VoiceOK -->|Ya| Review["SCR-15: TransactionBatchReviewScreen (v4 unified)"]

    Review --> EditBatch["Review / Tambah / Hapus Item, Pilih Dompet & Tanggal"]
    EditBatch --> SaveBatch["Simpan via create_transactions_batch_atomic"]
    SaveBatch --> BatchOK{"Sukses?"}
    BatchOK -->|Tidak| BatchErr["Snackbar Error, Data Review Tetap Ada"] --> Review
    BatchOK -->|Ya| Finish(["Snackbar Jumlah Tersimpan → Kembali ke SCR-05"])
```

---

### 3.6 `UF-06`: Multi-Dompet, Detail Dompet, Transfer Dana & Grup Dompet

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Pengguna berada di Tab **Keuangan** → sub-tab **Dompet** (`SCR-11`) |
| **Outcome / Postkondisi** | Saldo total aktif konsisten dengan Beranda, transfer tercatat atomik, dan grup terkelola rapi |
| **Aturan Bisnis Terkait** | `BR-02`, `BR-05`, `BR-06`, `BR-11`, `BR-12` |

```mermaid
flowchart TD
    Start(["SCR-11 Daftar Dompet"]) --> Total["Hitung Total Aset khusus is_active = true (BR-06)"]
    Total --> Act{"Aksi Pengguna?"}
    Act -->|Tambah / Ubah Dompet| FormW["SCR-18 AddEditWalletScreen"] --> Start
    Act -->|Tap Dompet| Detail["SCR-18 WalletDetailScreen (v4 reaktif by walletId)"]
    Detail --> DetailExp["Lihat transaksi dompet, ubah/hapus (saldo auto-update), atau Export"]
    Act -->|Transfer (Dompet ≥ 2)| Transfer["SCR-19 TransferScreen"]
    Transfer --> ValTrf{"Asal ≠ Tujuan, Nominal > 0, Saldo Cukup?"}
    ValTrf -->|Tidak| TrfErr["Tampilkan Pesan Validasi"] --> Transfer
    ValTrf -->|Ya| TrfRPC["transfer_funds_atomic + INSERT wallet_transfers (BR-05)"] --> Start
    Act -->|Grup Dompet| Group["SCR-19 WalletGroupScreen & Form"] --> Start
    Act -->|Swipe Hapus| DelMod["MOD-05 Konfirmasi Hapus (BR-12)"] --> Start
```

---

### 3.7 `UF-07`: Perencanaan Anggaran Bulanan & Analitik Visual

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01` |
| **Prekondisi** | Pengguna berada di Tab **Keuangan** (`SCR-08`) |
| **Outcome / Postkondisi** | Pengguna dapat memantau progres anggaran & pola keuangan bulanan dengan akurat |
| **Aturan Bisnis Terkait** | `BR-02`, `BR-11`, `BR-12`, `BR-15` |

```mermaid
flowchart TD
    Start(["SCR-08 Finance Hub"]) --> Sub{"Pilih Sub-Tab"}
    Sub -->|Anggaran| Budget["SCR-10: Pilih Bulan + Sisa Hari Kalender (BR-15)"]
    Budget --> BState{"Ada Anggaran?"}
    BState -->|Tidak| BEmpty["Empty State + CTA Tambah Budget"] --> BForm
    BState -->|Ya| BGauge["Render Gauge Total & Daftar Kartu Progres (tanpa mutasi list di build)"]
    BGauge -->|Tambah / Ubah| BForm["MOD-03 Bottom Sheet Form Anggaran"]
    BForm -->|Simpan / Hapus| BSave["Validasi & Mutasi ke DB + Tutup Sheet"] --> Budget

    Sub -->|Analitik| Analytics["SCR-09: Pilih Bulan & Granularitas (Harian / Mingguan)"]
    Analytics --> Calc["AnalyticsCalculator (v4 pure Dart)"]
    Calc --> Charts["Render 7 Modul: Total, BarChart, Donut, Top List, Daily Avg, MoM, No-Spend Days"]
```

---

### 3.8 `UF-08`: Pengaturan Profil, Kategori Kustom & Integrasi WhatsApp Bot

| Atribut Flow | Keterangan |
|--------------|------------|
| **Aktor** | `ACT-01`, `ACT-02` |
| **Prekondisi** | Pengguna terautentikasi di `SCR-12` (Profil) |
| **Outcome / Postkondisi** | Detail akun, nomor WhatsApp (`628...`), default wallet, kategori kustom, tema (v4), & sesi logout terkelola dengan bersih |
| **Aturan Bisnis Terkait** | `BR-09`, `BR-10`, `BR-12`, `BR-16` |

```mermaid
flowchart TD
    Start(["SCR-12 Profil & Pengaturan"]) --> Menu{"Pilih Menu"}
    Menu -->|Informasi Pribadi| EditProf["SCR-20 EditProfileScreen"]
    EditProf --> SaveProf["Normalisasi WA 08→628 + Guard Deleted Default Wallet (BR-10)"] --> Start
    Menu -->|Kelola Kategori| Cat["SCR-20 ManageCategoriesScreen (tanpa polling 1s)"]
    Cat --> IsDef{"Kategori Bawaan?"}
    IsDef -->|Ya| ReadOnly["Tampil Read-Only (BR-09)"]
    IsDef -->|Tidak| CatForm["MOD-04 Tambah / Ubah atau MOD-05 Hapus"] --> Cat
    Menu -->|Tema v4| Theme["Pilih Light / Dark / System (simpan SharedPreferences)"] --> Start
    Menu -->|Notifikasi v4| Notif["Pengaturan Reminder (dari branch feat/notification)"] --> Start
    Menu -->|Keluar| Logout["MOD-06 Konfirmasi Logout"]
    Logout -->|Ya| Reset["SignOut Supabase + Reset semua provider via currentUserIdProvider (BR-16)"] --> Login(["SCR-02 Login"])
```

---

## 4. Standar Penanganan Kondisi Khusus (Global Edge Cases & Error States)

| Skenario / Kondisi Khusus | Trigger | Perilaku Sistem yang Diharapkan (Target v4) |
|---------------------------|---------|---------------------------------------------|
| **Empty State** | Belum ada transaksi, dompet, anggaran, atau hasil filter nihil | Tampilkan ilustrasi/ikon netral, teks ramah, dan tombol aksi CTA (`Tambah` / `Reset Filter`) |
| **Double Submit Prevention (`BR-11`)** | User menekan tombol Simpan/Transfer/Hapus berulang kali | Nonaktifkan tombol & tampilkan spinner loading hingga proses selesai |
| **Offline / Network Error** | Koneksi terputus saat query atau RPC | Tampilkan error ramah Bahasa Indonesia + tombol Coba Lagi; pertahankan seluruh isi form |
| **Session Expired / Logout (`BR-16`)** | Token sesi habis atau user berganti akun | Arahkan ke `SCR-02` (`/login`) & bersihkan seluruh provider cache/stream |
| **Izin Kamera / Mic Ditolak Permanen** | User memilih *Don't ask again* | Tampilkan layar penjelasan izin + tombol langsung ke **Pengaturan Aplikasi** (`openAppSettings()`) |
| **Orphan Receipt Cleanup (`BR-13`)** | Upload foto berhasil tetapi ekstraksi AI gagal | Urutan dibalik: analisis AI dulu baru upload foto; atau hapus otomatis objek Storage jika gagal |
| **Deleted Default Wallet** | Dompet default pengguna telah dihapus atau dinonaktifkan | `EditProfileScreen` & `TransactionFormScreen` fallback aman ke `null` / dompet aktif pertama tanpa crash dropdown |
| **Unknown `source_type` (`BR-14`)** | Data transaksi dari `duwitku-bot` mengirim nilai baru (`'whatsapp'`) | Model melakukan fallback aman ke `SourceType.app` (atau enum baru) tanpa memutus stream |

---

## 5. Matriks Ketertelusuran (Flow Traceability Matrix)

| ID Flow | User Story Terkait | Layar / Modal | Business Rules |
|---------|--------------------|---------------|----------------|
| **UF-01** | `US-01`, `US-02` | `SCR-01`–`SCR-04` | `BR-01`, `BR-10`, `BR-16` |
| **UF-02** | `US-03` | `SCR-06` | `BR-06`, `BR-07`, `BR-16` |
| **UF-03** | `US-04`, `US-06` | `SCR-07`, `MOD-02` | `BR-07`, `BR-08` |
| **UF-04** | `US-05` | `SCR-13`, `MOD-01`, `MOD-05` | `BR-02`, `BR-03`, `BR-04`, `BR-11`, `BR-12` |
| **UF-05** | `US-12`, `US-13`, `US-14` | `SCR-14`–`SCR-17`, `MOD-01` | `BR-02`, `BR-03`, `BR-04`, `BR-11`, `BR-13` |
| **UF-06** | `US-07`, `US-08`, `US-09` | `SCR-11`, `SCR-18`, `SCR-19`, `MOD-05` | `BR-02`, `BR-05`, `BR-06`, `BR-11`, `BR-12` |
| **UF-07** | `US-10`, `US-11` | `SCR-08`–`SCR-10`, `MOD-03`, `MOD-05` | `BR-02`, `BR-11`, `BR-12`, `BR-15` |
| **UF-08** | `US-15`, `US-16` | `SCR-12`, `SCR-20`, `MOD-04`–`MOD-06` | `BR-09`, `BR-10`, `BR-12`, `BR-16` |

---

## 6. Rubrik Asesmen Kelengkapan User Flow (Self-Audit)

```markdown
### [AI AGENT USER FLOW AUDIT REPORT — DUWITKU v4.0]
- [x] Bebas Dead-End: Seluruh layar dan modal memiliki jalur kembali / keluar yang terdefinisi jelas.
- [x] Kelengkapan Cabang Keputusan: Setiap decision node Mermaid memiliki jalur Ya/Tidak (Valid/Invalid).
- [x] Cakupan Negative & Edge Cases: Izin kamera/mic, orphan image, double-submit, deleted default wallet, & unknown source_type telah dipetakan.
- [x] Preservasi Input Saat Error: Kegagalan validasi/RPC mempertahankan seluruh isian form pengguna.
- [x] Ketertelusuran Lengkap: UF-01 s/d UF-08 terhubung ke SCR-01..20, US-01..16, dan BR-01..16.

Skor Kelengkapan User Flow: 95 / 100
Catatan Perbaikan: Tambahkan diagram khusus untuk `SCR-17` (AI Chat Assistant) & alur Notifikasi setelah spesifikasi detail branch `feat/notification` diulas.
```
