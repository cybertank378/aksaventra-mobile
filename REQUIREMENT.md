# Spesifikasi Kebutuhan — Aksaventra CBT Mobile

Dokumen ini mendefinisikan kebutuhan fungsional dan non-fungsional aplikasi mobile **Aksaventra CBT** berdasarkan kontrak API pada repositori `aksaventra-cbt`.

---

## 1. Kebutuhan Fungsional (Functional Requirements)

### 1.1 Modul Autentikasi (`feature_auth`)
- **FR-AUTH-01**: Pengguna (Siswa / Pengawas) dapat login menggunakan kredensial via `POST /api/auth/login`.
- **FR-AUTH-02**: Sistem menyimpan token sesi dan Device ID secara terenkripsi serta menerapkan `SingleDeviceRule` agar 1 akun tidak aktif di dua perangkat bersamaan.
- **FR-AUTH-03**: Aplikasi dapat mengambil profil pengguna aktif via `GET /api/users/me`.
- **FR-AUTH-04**: Siswa dapat memverifikasi token ruang ujian sebelum masuk via `POST /api/auth/verify-token`.
- **FR-AUTH-05**: Pengguna dapat melakukan logout dan membersihkan sesi lokal via `POST /api/auth/logout`.
- **FR-AUTH-06**: Mendukung pertukaran token dari Moodle Launch via `POST /api/auth/moodle-launch` (deep link).

### 1.2 Modul Ujian & Lobby Siswa (`feature_exams`)
- **FR-EXAM-01**: Siswa dapat melihat daftar ujian yang tersedia beserta status jadwalnya via `GET /api/student/exams`.
- **FR-EXAM-02**: Siswa dapat membaca pengumuman aktif dari panitia via `GET /api/announcements`.
- **FR-EXAM-03**: Sebelum memulai ujian, aplikasi mengunduh snapshot soal via `GET /api/exams/[id]/snapshot` dan menyimpannya ke Local Vault terenkripsi.

### 1.3 Modul Pengerjaan Ujian (`feature_attempts`)
- **FR-ATT-01**: Siswa dapat memulai atau melanjutkan sesi ujian via `POST /api/attempts`.
- **FR-ATT-02**: Setiap perubahan jawaban langsung disimpan ke Local Vault (offline-first) dan disinkronkan secara batch ke server via `POST /api/attempts/[id]/sync`.
- **FR-ATT-03**: Aplikasi menampilkan timer hitung mundur yang tersinkronisasi dengan waktu server (`ServerDeltaTimer`), bukan waktu lokal perangkat.
- **FR-ATT-04**: Aplikasi mendeteksi pelanggaran (keluar aplikasi, split-screen, kehilangan fokus) dan mengirim log pelanggaran via `POST /api/attempts/[id]/violation` serta mengevaluasi batas strike (`StrikeEvaluationRule`).
- **FR-ATT-05**: Siswa dapat mengirimkan jawaban akhir (manual atau otomatis saat waktu habis) via `POST /api/attempts/[id]/submit`.
- **FR-ATT-06**: Mendukung rendering soal berformat HTML, gambar, dan rumus matematika (LaTeX/KaTeX).

### 1.4 Modul Pengawas / Proctor (`feature_proctor`)
- **FR-PROC-01**: Pengawas dapat memantau daftar peserta dan status pengerjaan secara berkala via `GET /api/proctor/[examId]/participants`.
- **FR-PROC-02**: Pengawas dapat mengeksekusi aksi kontrol peserta (`LOCK`, `UNLOCK`, `EXTEND_TIME`, `RESET_DEVICE`, `FORCE_SUBMIT`) via `POST /api/proctor/[examId]/action`.
- **FR-PROC-03**: Pengawas dapat merotasi token ruang ujian via `POST /api/proctor/[examId]/rotate-token`.
- **FR-PROC-04**: Pengawas dan peserta dapat berkomunikasi secara real-time melalui chat via `POST /api/proctor/chat` dan stream SSE `GET /api/proctor/chat/stream`.

---

## 2. Kebutuhan Non-Fungsional (Non-Functional Requirements)
- **NFR-01 (Independensi Modul)**: Setiap package di `packages/` harus dapat dikompilasi dan diuji secara terpisah tanpa membutuhkan package fitur lain.
- **NFR-02 (Offline Resilience)**: Siswa tetap dapat mengerjakan ujian hingga 100% offline setelah snapshot diunduh, dan jawaban otomatis tersinkronisasi begitu koneksi pulih.
- **NFR-03 (Performa)**: Transisi antar nomor soal < 100ms; penyimpanan jawaban ke Local Vault < 50ms.
- **NFR-04 (Kompatibilitas)**: Mendukung Android 9.0 (API 28)+ dan iOS 14.0+.
- **NFR-05 (Kualitas Kode & TDD)**: Coverage unit test domain & application ≥ 90%, zero linter error (`dart analyze --fatal-infos`).