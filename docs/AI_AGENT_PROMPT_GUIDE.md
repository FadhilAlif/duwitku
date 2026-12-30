# Panduan Integrasi AI Agent — Dokumentasi Proyek Duwitku
### System Prompts, Templates Audit, dan Workflow Eksekusi Mandiri (v3.0.0 → v4.0)

Dokumen ini adalah panduan operasional bagi pemilik proyek (**Fadhil Alif**) saat bekerja bersama **AI Coding Agents** (Antigravity, Claude, ChatGPT, GitHub Copilot, Roo Code, dll.) di repositori `FadhilAlif/duwitku`.

Tujuannya agar AI Agent:
1. **Memahami kondisi existing (v3.0.0) & target (v4.0)** secara utuh tanpa mengarang nama kolom atau merusak `duwitku-bot`.
2. **Mengaudit & menilai** kualitas dokumen maupun kode terhadap standar yang sudah disepakati.
3. **Mengeksekusi refactor, bugfix, test, dan fitur baru** secara bertahap sesuai aturan keras `AGENTS.md` sambil memperbarui `docs/PROGRESS.md`.

---

## Ekosistem Dokumentasi Duwitku

```text
┌──────────────────────────────────────────────────────────┐
│                     docs/PRD.md                          │
│     (Kebutuhan Produk, Scope v3/v4, & BR-01..BR-16)      │
└────────────────────────────┬─────────────────────────────┘
                             │ mendasari
                             ▼
┌──────────────────────────────────────────────────────────┐
│                 docs/ARCHITECTURE.md                     │
│  (As-Is vs To-Be, ERD Aktual, Sequence Flow, ADR-01..06) │
└────────────────────────────┬─────────────────────────────┘
                             │ diturunkan menjadi
        ┌────────────────────┼────────────────────┐
        ▼                    ▼                    ▼
┌─────────────────┐ ┌──────────────────┐ ┌──────────────────┐
│    AGENTS.md    │ │ docs/USER_FLOW.md│ │ docs/PROGRESS.md │
│ (Hard Boundaries│ │ & USER_STORY.md  │ │ (Fase 0-8, Log,  │
│ & Kontrak Teknis│ │ (UF/SCR/US/AC)   │ │  & Blocker)      │
└─────────────────┘ └──────────────────┘ └──────────────────┘
                             │
                             ▼
                    ┌──────────────────┐
                    │docs/USER_GUIDE.md│
                    │ (Panduan End-User│
                    │  & Screenshot)   │
                    └──────────────────┘
```

---

## 1. Prompts Mode Asesmen & Audit (Assessment Mode)

### A. Audit Perubahan Kode terhadap `AGENTS.md` & `ARCHITECTURE.md`
```markdown
Bertindaklah sebagai Principal Flutter & Supabase Architect.
Baca `AGENTS.md` (terutama Bab 3 Hard Boundaries) dan `docs/ARCHITECTURE.md`.
Audit perubahan kode yang baru dibuat (atau branch/PR saat ini) terhadap kriteria berikut:
1. Apakah ada pemanggilan langsung `Supabase.instance.client` di layer UI?
2. Apakah ada read-modify-write saldo di Dart atau polling `Stream.periodic` ke Supabase?
3. Apakah ada warna hardcoded (`Colors.*` / `Color(0xFF...)`) atau file screen > 400 baris pada layar v4?
4. Apakah ada `GEMINI_API_KEY`, `.env`, atau secret yang bocor ke kode/APK?
5. Apakah seluruh `setState` pada async callback sudah dicek `mounted` dan aksi simpan punya loading guard (`BR-11`)?

Keluarkan laporan:
- Skor Kepatuhan (0 - 100)
- Daftar Pelanggaran beserta path file & nomor baris
- Perbaikan konkret yang siap diterapkan
```

### B. Audit Dokumen PRD / Architecture / Flow / Story / Guide
```markdown
Bertindaklah sebagai Lead Product Architect & QA Reviewer untuk Duwitku.
Periksa dokumen di folder `docs/` (`PRD.md`, `ARCHITECTURE.md`, `USER_FLOW.md`, `USER_STORY.md`, `USER_GUIDE.md`) dan verifikasi:
1. Konsistensi kode ID lintas dokumen (`G-01..06`, `BR-01..16`, `SCR-01..20`, `UF-01..08`, `US-01..16`, `ADR-01..06`).
2. Sinkronisasi nama tabel & kolom di `docs/ARCHITECTURE.md` dan `AGENTS.md` terhadap model Dart aktual di repositori.
3. Kesiapan Acceptance Criteria (`Given-When-Then`) untuk langsung diubah menjadi unit/widget test.

Laporkan skor kelengkapan, temuan ketidakcocokan, dan daftar revisi spesifik.
```

---

## 2. Prompts Mode Eksekusi per Fase (Siap Pakai)

### Template Umum Memulai Fase
```markdown
Halo Agent, kita lanjut mengerjakan re-engineering Duwitku v4 pada branch `reengineer/v4`.
Sebelum menulis atau memodifikasi kode apa pun:
1. Baca dan patuhi seluruh aturan pada `AGENTS.md` (khususnya Bab 3 Hard Boundaries).
2. Baca `docs/PROGRESS.md` untuk memeriksa fase aktif dan blocker yang belum selesai.
3. Baca kontrak terkait di `docs/ARCHITECTURE.md` dan aturan `BR-XX` di `docs/PRD.md` serta `AC-XX` di `docs/USER_STORY.md`.
4. Kerjakan hanya task yang diminta dalam PR/perubahan kecil yang mudah direview.
5. Setelah selesai:
   - Jalankan `dart format .`, `flutter analyze`, dan `flutter test`.
   - Centang checkbox (- [x]) yang selesai pada `docs/PROGRESS.md`, perbarui status fase, dan tambahkan entri Log Aktivitas.
```

### Contoh Cepat — Eksekusi Fase 1 (SQL Migrations & Atomic RPC)
```markdown
Ikuti `AGENTS.md` dan `docs/ARCHITECTURE.md` Bab 3–5.
Kerjakan Fase 1 di `docs/PROGRESS.md`: buatkan skrip migrasi di `supabase/migrations/` untuk dokumentasi 7 tabel eksisting + RLS, tabel additive `wallet_transfers`, serta 5 PostgreSQL RPC atomik (`create_transaction_atomic`, `update_transaction_atomic`, `delete_transaction_atomic`, `create_transactions_batch_atomic`, `transfer_funds_atomic`). Jangan ubah nama kolom eksisting agar `duwitku-bot` tetap kompatibel. Perbarui `docs/PROGRESS.md` setelah selesai.
```

### Contoh Cepat — Eksekusi Fase 4 (Bugfix Kritis T1.1–T1.6)
```markdown
Ikuti `AGENTS.md`, `docs/PRD.md` (`BR-02`..`BR-16`), dan `docs/USER_STORY.md` (`US-02`..`US-13`).
Kerjakan task T1.1 s/d T1.3 di Fase 4 pada `docs/PROGRESS.md`: isolasi filter Beranda vs Transaksi, perbaiki chart 7 hari lintas bulan, loading guard anti double-submit di `TransactionFormScreen`, fix reset `amountRange`, dan tangani error swipe-delete. Sertakan unit/widget test terkait, jalankan `flutter analyze` & `flutter test`, lalu update `docs/PROGRESS.md`.
```

### Contoh Cepat — Eksekusi Fase 7 (Rombak UI di Lokal dengan Hot Reload)
```markdown
Ikuti Design System v4 (`DuwitkuColors`, `AppTheme`) dan `AGENTS.md` Bab 3B (0 hardcoded color, ≤ 400 baris per screen, WCAG AA Light & Dark Mode).
Rombak layar Beranda (`SCR-06`) tanpa mengubah kontrak data provider. Verifikasi tidak ada `RenderFlex overflow` pada lebar layar 360dp dan tidak ada overlap dengan bottom navigation / tombol tambah cepat. Setelah selesai, jalankan `flutter analyze` dan update `docs/PROGRESS.md`.
```

---

## 3. Workflow Penambahan Fitur Baru v4

Setiap kali menambahkan fitur baru di luar daftar saat ini, ikuti urutan wajib berikut:
1. **Update Spesifikasi**: Tambahkan kebutuhan & aturan `BR-XX` di `docs/PRD.md`, alur di `docs/USER_FLOW.md`, dan story/AC di `docs/USER_STORY.md`.
2. **Update Arsitektur (jika menyentuh DB/API)**: Perbarui `docs/ARCHITECTURE.md` dan `AGENTS.md`, serta simpan DDL baru di `supabase/migrations/`.
3. **Implementasi Berlapis**: Model/UseCase (`domain/`) → Repo/Service (`data/`) → ViewModel & Screen (`ui/features/`).
4. **Pengujian Mandiri**: Tambahkan test di `test/` dan pastikan `flutter analyze` serta `flutter test` hijau.
5. **Update Progres & Panduan**: Centang di `docs/PROGRESS.md` dan perbarui `docs/USER_GUIDE.md` bila berdampak pada alur pengguna akhir.

---

## 4. Matriks Keselarasan Antar Dokumen Duwitku

| Aspek Proyek | `PRD.md` | `ARCHITECTURE.md` | `AGENTS.md` | `USER_FLOW.md` | `USER_STORY.md` | `USER_GUIDE.md` | `PROGRESS.md` |
|---|---|---|---|---|---|---|---|
| **Goals & Scope** | Bab 2 & 4 (`G-01..06`) | Bab 1.1 (As-Is/To-Be) | Bab 1 | Bab 1–2 | Bab 1.1 (`EP-01..07`) | Bab 1 | Tabel Ringkasan |
| **Model Data & DB** | Bab 5.3–5.7 | Bab 3 (ERD Aktual + v4) | Bab 4 (DDL SQL) | - | Catatan Teknis | - | Fase 1 |
| **Aturan Bisnis (`BR`)** | Bab 5.8 (`BR-01..16`) | Bab 5 (Sequence Flow) | Bab 6 | Bab 3 & 5 | Bab 3 (AC BDD) | Bab 5 (Troubleshooting) | Fase 4 |
| **Hard Boundaries** | Bab 5.8 & 6 | Bab 2 & 6 (`ADR-01..06`) | Bab 3 (❌/✅) | Bab 4 (Edge Cases) | Bab 2.2 (DoD) | - | Fase 8 (Final Audit) |
| **Layar & Alur** | Bab 5.1–5.7 | Bab 8.2 (Routes) | Bab 2 | Bab 1.3 (`SCR`/`MOD`) & 3 (`UF`) | Bab 3 | Bab 2–3 (+ screenshot) | Fase 6–7 |
| **Test & Release** | Bab 6–8 | Bab 4.2 & 9 | Bab 8–10 | Bab 6 | Bab 2 & 3 (`AC`) | Bab 8 | Fase 5 & 8 |
