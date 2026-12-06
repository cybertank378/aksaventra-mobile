# Epic 4: Modul Pengerjaan Ujian & Anti-Cheat (`feature_attempts`)

Fokus Epic ini adalah jantung aplikasi CBT: pengerjaan soal, antrean sinkronisasi jawaban offline-first, timer anti-tampering, dan deteksi pelanggaran native.

---

## ISSUE-12: Domain Rules (`StrikeEvaluationRule`) & UseCase Start/Submit Attempt (TDD)
- **Target Package**: `packages/features/feature_attempts`
- **Dependensi**: ISSUE-02
- **Deskripsi**: Mengimplementasikan `AttemptSessionEntity`, `StrikeEvaluationRule`, `StartAttemptUseCase` (`POST /api/attempts`), dan `SubmitAttemptUseCase` (`POST /api/attempts/[id]/submit`).
- **Skenario TDD Wajib**:
  - `StrikeEvaluationRule`: mengevaluasi batas strike (peringatan vs auto-lock / force-submit).
  - `SubmitAttemptUseCase`: wajib menyinkronkan antrean jawaban terakhir sebelum memanggil submit, lalu membersihkan Local Vault jika submit sukses.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus dengan coverage ≥ 95%.

---

## ISSUE-13: Offline-First Answer Queue & `SyncAnswerQueueUseCase` (TDD)
- **Target Package**: `packages/features/feature_attempts`
- **Dependensi**: ISSUE-04, ISSUE-12
- **Deskripsi**: Mengimplementasikan penyimpanan jawaban lokal segera dan sinkronisasi batch ke `POST /api/attempts/[id]/sync` dengan retry otomatis.
- **Skenario TDD Wajib**:
  - Saat jaringan normal: batch dikirim dan ditandai `synced` di Local Vault.
  - Saat offline/timeout: jawaban tetap `pending` di Local Vault (tidak pernah hilang).
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test `SyncAnswerQueueUseCase` dan `AttemptApiAdapter` lulus.

---

## ISSUE-14: Native Security Port & `RecordViolationUseCase` (TDD)
- **Target Package**: `packages/features/feature_attempts`
- **Dependensi**: ISSUE-12
- **Deskripsi**: Membuat `DeviceSecurityPort` (Android `FLAG_SECURE`, Lock Task Mode, App Lifecycle Observer) dan `RecordViolationUseCase` (`POST /api/attempts/[id]/violation`).
- **Skenario TDD Wajib**:
  - Ketika `DeviceSecurityPort` memancarkan event pelanggaran, `RecordViolationUseCase` mengirim log ke server dan mengevaluasi status kunci lokal.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus dengan mock `DeviceSecurityPort`.
  - [ ] Platform channel Android `FLAG_SECURE` terverifikasi di perangkat fisik.

---

## ISSUE-15: UI Exam Workspace (`ExamWorkspacePage`)
- **Target Package**: `packages/features/feature_attempts`
- **Dependensi**: ISSUE-05, ISSUE-13, ISSUE-14
- **Deskripsi**: Membangun layar pengerjaan soal sesuai `Designs.md` (render HTML/LaTeX, zoom font, `AksaTimerChip`, `SyncBanner`, `QuestionNumberSheet`, dan `ViolationOverlay`).
- **Kriteria Penerimaan (AC)**:
  - [ ] Widget test perpindahan soal, pemilihan jawaban, penandaan ragu-ragu, dan konfirmasi submit lulus.