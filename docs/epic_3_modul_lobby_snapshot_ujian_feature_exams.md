# Epic 3: Modul Lobby & Snapshot Ujian (`feature_exams`)

Fokus Epic ini adalah menampilkan daftar ujian siswa, pengumuman aktif, serta mengunduh dan mengamankan snapshot soal ke Local Vault sebelum ujian dimulai.

---

## ISSUE-09: Domain & UseCase Daftar Ujian & Pengumuman (TDD)
- **Target Package**: `packages/features/feature_exams`
- **Dependensi**: ISSUE-02
- **Deskripsi**: Mengimplementasikan `ExamEntity`, `AnnouncementEntity`, `ExamRemotePort`, `GetStudentExamsUseCase` (`GET /api/student/exams`), dan `GetAnnouncementsUseCase` (`GET /api/announcements`).
- **Skenario TDD Wajib**:
  - Pemetaan status ujian berdasarkan waktu server (*Upcoming*, *Active*, *Finished*).
  - Penanganan daftar ujian kosong dan error jaringan.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus dengan coverage ≥ 90%.

---

## ISSUE-10: UseCase Unduh & Cache Snapshot Soal (TDD)
- **Target Package**: `packages/features/feature_exams`
- **Dependensi**: ISSUE-04, ISSUE-09
- **Deskripsi**: Mengimplementasikan `DownloadExamSnapshotUseCase` (`GET /api/exams/[id]/snapshot`) yang menyimpan paket soal ke Local Vault terenkripsi.
- **Skenario TDD Wajib**:
  - Snapshot berhasil diunduh → wajib tersimpan di `LocalVaultPort` sebelum mengembalikan `Success`.
  - Jika penyimpanan lokal gagal → mengembalikan `VaultFailure`.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus 100%.

---

## ISSUE-11: Adapter API & UI Lobby Siswa (`feature_exams`)
- **Target Package**: `packages/features/feature_exams`
- **Dependensi**: ISSUE-03, ISSUE-05, ISSUE-10
- **Deskripsi**: Membangun `ExamApiAdapter`, state management lobby, `StudentLobbyPage`, dan modal input token ujian.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test `ExamApiAdapter` lulus.
  - [ ] Widget test `StudentLobbyPage` (loading, empty state, error state, list ujian) lulus.