# Epic 2: Modul Autentikasi (`feature_auth`)

Fokus Epic ini adalah menangani login, manajemen sesi, `SingleDeviceRule`, verifikasi token ujian, dan integrasi Moodle Launch secara independen.

---

## ISSUE-06: Domain & UseCase Login, Logout, dan `SingleDeviceRule` (TDD)
- **Target Package**: `packages/features/feature_auth`
- **Dependensi**: ISSUE-02
- **Deskripsi**: Mengimplementasikan `UserSessionEntity`, `SingleDeviceRule`, `AuthRemotePort`, `LoginUseCase`, dan `LogoutUseCase`.
- **Skenario TDD Wajib**:
  - Login berhasil → menyimpan token & `deviceId` ke `TokenStoragePort`.
  - Login gagal (kredensial salah / konflik perangkat `SingleDeviceRule`) → mengembalikan `DomainFailure` / `NetworkFailure` tanpa menyimpan sesi.
  - Logout → memanggil API logout dan membersihkan storage lokal.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus dengan coverage ≥ 95%.

---

## ISSUE-07: UseCase Verifikasi Token Ujian & Moodle Launch (TDD)
- **Target Package**: `packages/features/feature_auth`
- **Dependensi**: ISSUE-06
- **Deskripsi**: Mengimplementasikan `VerifyExamTokenUseCase` (`POST /api/auth/verify-token`) dan `ExchangeMoodleLaunchTokenUseCase` (`POST /api/auth/moodle-launch`).
- **Skenario TDD Wajib**:
  - Token kosong / panjang tidak sesuai → gagal di validasi domain sebelum memanggil API.
  - Token valid → mengembalikan `Success`.
  - Token kedaluwarsa / salah ruang → mengembalikan `Failure` dengan pesan yang jelas.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus 100%.

---

## ISSUE-08: Adapter API & Halaman Login (`feature_auth`)
- **Target Package**: `packages/features/feature_auth`
- **Dependensi**: ISSUE-03, ISSUE-04, ISSUE-05, ISSUE-07
- **Deskripsi**: Membuat `AuthApiAdapter` (terhubung ke `/api/auth/*` dan `/api/users/me`), state management (`AuthNotifier`), dan UI `LoginPage`.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test `AuthApiAdapter` (mock `ApiHttpClient`) lulus.
  - [ ] Widget test `LoginPage` (validasi form, loading indicator, error banner) lulus.