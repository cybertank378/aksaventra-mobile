# Epic 5: Modul Pengawas / Proctor (`feature_proctor`)

Fokus Epic ini adalah menyediakan dashboard pengawasan mobile bagi pengawas ruang ujian lengkap dengan kontrol peserta dan live chat SSE.

---

## ISSUE-16: Monitoring Peserta, Aksi Proctor & Rotasi Token (TDD)
- **Target Package**: `packages/features/feature_proctor`
- **Dependensi**: ISSUE-02, ISSUE-03
- **Deskripsi**: Mengimplementasikan `ParticipantMonitorEntity`, `GetRoomParticipantsUseCase`, `ExecuteProctorActionUseCase` (`LOCK`, `UNLOCK`, `EXTEND_TIME`, `RESET_DEVICE`, `FORCE_SUBMIT`), dan `RotateRoomTokenUseCase`.
- **Skenario TDD Wajib**:
  - Validasi payload aksi (contoh: `EXTEND_TIME` wajib memiliki durasi menit > 0).
  - Unit test `ProctorApiAdapter` untuk seluruh endpoint `/api/proctor/[examId]/*`.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus dengan coverage ≥ 90%.

---

## ISSUE-17: Real-Time Proctor Chat via SSE (TDD)
- **Target Package**: `packages/features/feature_proctor`
- **Dependensi**: ISSUE-03, ISSUE-16
- **Deskripsi**: Mengimplementasikan stream chat real-time dari `GET /api/proctor/chat/stream` dan pengiriman pesan via `POST /api/proctor/chat`.
- **Skenario TDD Wajib**:
  - Event pesan masuk dari `SseStreamClient` terurut rapi di state chat.
  - Mekanisme auto-reconnect saat koneksi SSE terputus.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test stream chat dan pengiriman pesan lulus.

---

## ISSUE-18: UI Dashboard Pengawas Mobile (`ProctorRoomPage`)
- **Target Package**: `packages/features/feature_proctor`
- **Dependensi**: ISSUE-05, ISSUE-17
- **Deskripsi**: Membangun halaman monitoring peserta dengan filter status, kartu token aktif + tombol rotasi, `ProctorActionSheet`, dan bottom sheet live chat.
- **Kriteria Penerimaan (AC)**:
  - [ ] Widget test daftar peserta, filter status, dan dialog konfirmasi aksi pengawas lulus.