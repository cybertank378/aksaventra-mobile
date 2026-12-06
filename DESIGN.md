# Desain UI/UX & Design System — Aksaventra CBT Mobile

Dokumen ini menjadi acuan visual dan interaksi untuk paket `core_design_system` serta seluruh layar pada aplikasi mobile **Aksaventra CBT**. Desain berfokus pada **keterbacaan tinggi (high readability)**, **minim distraksi saat ujian**, dan **kejelasan status real-time**.

---

## 1. Prinsip Desain
1. **Distraction-Free Exam Mode**: Layar pengerjaan soal harus bersih, kontras tinggi, dan bebas elemen visual yang tidak relevan agar siswa fokus.
2. **Instant Feedback**: Setiap aksi (memilih jawaban, status sinkronisasi offline/online, sisa waktu) harus memberikan umpan balik visual dalam < 100ms.
3. **Ergonomi Mobile (Thumb-Zone Friendly)**: Navigasi soal (*Sebelumnya*, *Ragu-ragu*, *Selanjutnya*) ditempatkan di area bawah layar agar mudah dijangkau ibu jari.
4. **Atomic Design**: Seluruh komponen di `core_design_system` dibangun secara hierarkis (*Tokens → Atoms → Molecules → Organisms*).

---

## 2. Design Tokens

### 2.1 Palet Warna (Color Tokens)
| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primary` | `#1D4ED8` | Tombol aksi utama, indikator soal aktif, highlight navigasi |
| `primarySurface` | `#EFF6FF` | Background opsi jawaban terpilih, highlight kartu aktif |
| `surface` | `#FFFFFF` | Background utama halaman dan kartu soal |
| `background` | `#F8FAFC` | Background kanvas aplikasi (Lobby & Proctor) |
| `textPrimary` | `#0F172A` | Teks soal, judul, label utama |
| `textSecondary` | `#475569` | Metadata ujian, subjudul, keterangan waktu |
| `success` | `#15803D` | Status tersinkronisasi (*Synced*), soal terjawab, peserta selesai |
| `warning` | `#B45309` | Penanda *Ragu-ragu*, status offline/pending sync, peringatan strike 1 |
| `danger` | `#B91C1C` | Timer kritis (< 5 menit), pelanggaran berat / terkunci, aksi *Force Submit* |
| `border` | `#E2E8F0` | Garis pemisah kartu, border opsi jawaban |

### 2.2 Tipografi (Typography)
- **Font Family**: `Inter` (UI & teks umum) dan `JetBrains Mono` (Timer, Token Ujian, Kode Peserta).
- **Skala Teks**:
  - `headingLg`: 22sp, Bold (Judul Halaman / Nama Ujian)
  - `headingMd`: 18sp, SemiBold (Header Kartu / Dialog)
  - `questionBody`: 16sp, Regular, Line-height `1.6` (Teks soal — mendukung zoom font oleh siswa: 14sp / 16sp / 18sp / 20sp)
  - `optionLabel`: 15sp, Medium (Pilihan jawaban A–E)
  - `caption`: 12sp, Medium (Status sync, timestamp, badge)

### 2.3 Spacing & Radius
- **Grid Dasar**: kelipatan `4dp` (`xs: 4`, `sm: 8`, `md: 16`, `lg: 24`, `xl: 32`).
- **Border Radius**: `8dp` (Input & Button), `12dp` (Card & Option Tile), `999dp` (Pill Badge).

---

## 3. Struktur Komponen (`core_design_system`)

### Atoms
- `AksaButton` (Primary, Secondary, Danger, Ghost, Loading state)
- `AksaTextField` (Password toggle, Token OTP/Uppercase input)
- `AksaStatusBadge` (Online/Offline, Synced/Pending, Locked/Active)
- `AksaTimerChip` (Monospace countdown, berubah merah & berdenyut saat < 5 menit)

### Molecules
- `ExamScheduleCard` (Judul mapel, jadwal, durasi, status tombol *Mulai/Lanjutkan*)
- `AnswerOptionTile` (Label huruf `A`–`E`, konten HTML/LaTeX, state terpilih/tidak terpilih)
- `SyncBanner` (Bar tipis di atas layar ujian saat offline: *"Mode Offline — 3 jawaban menunggu sinkronisasi"*)
- `ParticipantMonitorTile` (Nama siswa, kelas, progress soal, jumlah strike, status koneksi)

### Organisms
- `QuestionNumberSheet` (Bottom sheet grid nomor soal dengan kode warna: Hijau = Terjawab, Kuning = Ragu-ragu, Abu-abu = Belum dijawab, Biru = Aktif)
- `ExamBottomNavBar` (Tombol *Sebelumnya*, *Ragu-ragu*, *Daftar Soal*, *Selanjutnya / Selesai*)
- `ProctorActionSheet` (Bottom sheet aksi cepat pengawas: *Extend Time*, *Unlock Strike*, *Reset Device*, *Lock*, *Force Submit*)

---

## 4. Blueprint Layar Utama

### 4.1 Layar Login (`feature_auth`)
- Logo Aksaventra CBT + indikator status koneksi server (`/api/health`).
- Form Username/NISN & Password.
- Informasi `Device ID` singkat di footer untuk keperluan verifikasi pengawas.

### 4.2 Lobby Siswa (`feature_exams`)
- **Header**: Salam nama siswa, kelas, dan tombol Logout.
- **Banner Pengumuman**: Carousel/kartu pengumuman aktif dari panitia.
- **Daftar Ujian**: Kartu ujian yang dikelompokkan (*Sedang Berlangsung*, *Akan Datang*, *Selesai*).
- **Modal Token**: Dialog input 6 karakter token ruang ujian sebelum mengunduh snapshot soal.

### 4.3 Exam Workspace (`feature_attempts`)
- **Top Bar (Fixed)**: Nomor soal (`12 / 40`), tombol pengatur ukuran font (`A-` / `A+`), `AksaTimerChip`, dan ikon status sinkronisasi.
- **Content Area (Scrollable)**: Render soal HTML + gambar (bisa di-zoom) + rumus LaTeX + daftar `AnswerOptionTile` / input esai.
- **Bottom Bar (Fixed)**: `ExamBottomNavBar`.
- **Violation Overlay**: Layar penuh semi-transparan dengan peringatan tegas apabila siswa terdeteksi keluar aplikasi atau melakukan split-screen.

### 4.4 Dashboard Pengawas (`feature_proctor`)
- **Header Ruang**: Nama ujian, Kartu Token Aktif + tombol *Rotate Token*, dan badge jumlah peserta aktif.
- **Filter Bar**: Chip filter (*Semua*, *Mengerjakan*, *Bermasalah/Strike*, *Terkunci*, *Selesai*).
- **Daftar Peserta**: List `ParticipantMonitorTile` dengan tombol aksi cepat.
- **Floating Action Button**: Membuka *Proctor Live Chat* (SSE stream).