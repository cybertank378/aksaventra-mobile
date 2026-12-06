# Epic 1: Setup Monorepo & Core Packages

Fokus Epic ini adalah membangun fondasi workspace monorepo dan 4 paket `core` yang 100% independen sebelum modul fitur dibangun.

---

## ISSUE-01: Inisialisasi Dart Workspace & Konfigurasi Melos
- **Target Package**: Root Workspace (`pubspec.yaml`, `melos.yaml`)
- **Dependensi**: —
- **Deskripsi**: Menyiapkan struktur monorepo, konfigurasi Melos untuk menjalankan `analyze` dan `test` per modul secara independen, serta aturan linting bersama.
- **Kriteria Penerimaan (AC)**:
  - [ ] Struktur folder `apps/aksaventra_mobile`, `packages/core/*`, dan `packages/features/*` terbentuk.
  - [ ] `melos bootstrap`, `melos run analyze`, dan `melos run test:unit` berjalan tanpa error.

---

## ISSUE-02: Implementasi `core_foundation` (Pure Dart + TDD)
- **Target Package**: `packages/core/core_foundation`
- **Dependensi**: ISSUE-01
- **Deskripsi**: Membuat fondasi domain murni: `Result<T, E>`, hierarki `AppFailure` (`NetworkFailure`, `DomainFailure`, `VaultFailure`), `BaseUseCase`, dan `ServerDeltaTimer` berbasis `Stopwatch` (monotonic clock).
- **Skenario TDD Wajib**:
  - `Result.fold` memanggil `onSuccess` dan `onFailure` sesuai tipe.
  - `ServerDeltaTimer` tetap menghitung mundur secara akurat meski jam perangkat berubah.
- **Kriteria Penerimaan (AC)**:
  - [ ] Unit test lulus 100% dengan coverage ≥ 95%.
  - [ ] Pure Dart (tidak ada dependensi ke Flutter SDK).

---

## ISSUE-03: Implementasi `core_network` (HTTP Client & SSE Client + TDD)
- **Target Package**: `packages/core/core_network`
- **Dependensi**: ISSUE-02
- **Deskripsi**: Membuat abstraksi `ApiHttpClient` berbasis Dio, Auth/Cookie Interceptor, penanganan HTTP `401` (auto-logout trigger), pemetaan error ke `NetworkFailure`, serta `SseStreamClient` untuk `/api/proctor/chat/stream`.
- **Skenario TDD Wajib**:
  - Mapping status code `401`, `403`, `422`, `500`, dan `DioExceptionType.connectionTimeout` ke `NetworkFailure`.
  - Parsing chunk event SSE (`data: {...}\n\n`) menjadi Dart `Stream`.
- **Kriteria Penerimaan (AC)**:
  - [ ] Seluruh unit test HTTP adapter dan SSE parser lulus.

---

## ISSUE-04: Implementasi `core_storage` (Secure Storage & Encrypted Local Vault + TDD)
- **Target Package**: `packages/core/core_storage`
- **Dependensi**: ISSUE-02
- **Deskripsi**: Membuat `TokenStoragePort` (`flutter_secure_storage`) dan `LocalVaultDatabase` (Drift + enkripsi SQLCipher) untuk menyimpan snapshot soal dan antrean jawaban offline.
- **Skenario TDD Wajib**:
  - Insert, query pending answers, mark as synced, dan `clearAttemptData` pada in-memory SQLite.
- **Kriteria Penerimaan (AC)**:
  - [ ] Seluruh unit test Drift DAO lulus.

---

## ISSUE-05: Implementasi `core_design_system` (Atomic UI Kit)
- **Target Package**: `packages/core/core_design_system`
- **Dependensi**: ISSUE-01
- **Deskripsi**: Membangun tema aplikasi dan komponen UI sesuai `Designs.md` (`AksaButton`, `AksaTextField`, `AksaTimerChip`, `AnswerOptionTile`, `SyncBanner`, `QuestionNumberSheet`).
- **Kriteria Penerimaan (AC)**:
  - [ ] Widget test untuk setiap komponen utama lulus.
  - [ ] Tidak bergantung pada modul fitur (`feature_*`).