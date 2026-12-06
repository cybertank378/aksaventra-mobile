# Aksaventra CBT Mobile — Workspace Agent Rules

Aturan ini **wajib dipatuhi** di setiap task: pembuatan kode, refactoring, pengujian, dan commit di workspace `aksaventra_mobile_workspace`.

Sumber acuan sesuai isi folder proyek:
- Root repo: `PLANNING.md`, `SKILLS.md`, `SECURITY.md`, `DESIGN.md`.
- `docs/epic_1_*.md` s.d. `docs/epic_6_*.md`: daftar issue, skenario TDD wajib, dan kriteria penerimaan (AC).
- Rujukan `Designs.md` di file epic berarti `DESIGN.md` di root repo.

Jika aturan di bawah bertentangan dengan permintaan task, hentikan dan tanyakan ke user sebelum melanggarnya.

---

## 1. Arsitektur Monorepo (Dart Workspace + Melos)

```text
aksaventra_mobile_workspace/
├── pubspec.yaml                  # Dart Workspace root
├── melos.yaml
├── apps/
│   └── aksaventra_mobile/        # Composition Root: DI (get_it), Routing (go_router), App Shell
└── packages/
    ├── core/
    │   ├── core_foundation/      # Pure Dart: Result, AppFailure, ServerDeltaTimer, BaseUseCase
    │   ├── core_network/         # Dio ApiHttpClient, Auth Interceptor, Retry, SseStreamClient
    │   ├── core_storage/         # TokenStoragePort (secure storage), LocalVaultDatabase (Drift + SQLCipher)
    │   └── core_design_system/   # Atomic UI Kit
    └── features/
        ├── feature_auth/
        ├── feature_exams/
        ├── feature_attempts/
        └── feature_proctor/
```

### Aturan dependensi
- **DILARANG KERAS cross-feature import.** Paket `feature_*` tidak boleh mengimpor atau mendeklarasikan dependensi ke `feature_*` lain, baik di `pubspec.yaml` maupun lewat `import 'package:feature_...'`.
- Komunikasi lintas fitur hanya lewat kontrak (abstract interface) di `core_foundation`, lalu dirakit di `apps/aksaventra_mobile`.
- Arah dependensi yang sah: `apps` → `feature_*` → `core_*`. Paket `core_*` tidak boleh bergantung pada `feature_*` maupun `apps`.
- `core_foundation` wajib **100% Pure Dart** (tanpa Flutter SDK).
- `get_it` hanya dirakit di `apps/aksaventra_mobile`. Paket fitur tidak boleh mengakses service locator global.
- Route didaftarkan secara modular: tiap fitur mengekspos definisi route-nya, lalu `apps` yang menggabungkan ke `GoRouter`.

---

## 2. Hexagonal Architecture (Ports & Adapters), 4 Layer

Setiap paket `packages/features/*` wajib memakai struktur berikut:

```text
lib/src/
├── domain/          # Pure Dart
│   ├── entities/
│   ├── ports/       # abstract interface class
│   └── rules/
├── application/     # Pure Dart
│   └── usecases/
├── infrastructure/
│   ├── adapters/
│   └── dto/
└── presentation/
    ├── state/       # Riverpod / Bloc
    ├── pages/
    └── widgets/
```

| Layer | Isi | Boleh mengimpor | Dilarang mengimpor |
| :--- | :--- | :--- | :--- |
| `domain` | Entities, ports, business rules | `dart:*` (kecuali `dart:io`, `dart:ui`), `core_foundation` | `package:flutter/*`, `dio`, `drift`, `flutter_secure_storage`, layer lain |
| `application` | Use case yang mengorkestrasi ports & rules | `domain`, `core_foundation` | `package:flutter/*`, `dio`, `drift`, `infrastructure`, `presentation` |
| `infrastructure` | Implementasi port: adapter, DTO, JSON mapper, Drift DAO | `domain`, `core_network`, `core_storage`, `core_foundation` | `presentation` |
| `presentation` | State management, pages, widget fitur | `application`, `domain` (entity), `core_design_system` | `infrastructure` secara langsung, `dio`, `drift` |

- Port didefinisikan sebagai `abstract interface class` di `domain/ports/`.
- Semua akses native (platform channel, lifecycle, `FLAG_SECURE`) masuk ke `infrastructure` di balik sebuah port.
- Implementasi adapter disuntikkan ke use case dari Composition Root, bukan di-instansiasi di dalam layer fitur.

---

## 3. Error Handling: `Result<T, AppFailure>`

- Setiap use case dan setiap method port yang bisa gagal **wajib** mengembalikan `Result<T, AppFailure>` (atau `Future<Result<T, AppFailure>>` / `Stream<Result<T, AppFailure>>`).
- Hierarki failure (sealed class di `core_foundation`): `NetworkFailure`, `DomainFailure`, `VaultFailure`.
- **Dilarang** melempar exception mentah ke `presentation`. Adapter di `infrastructure` wajib menangkap `DioException`, error Drift/SQLite, dan error platform channel, lalu memetakannya ke `Failure(AppFailure)`.
- Presentation mengonsumsi hasil dengan `fold` atau `switch` exhaustive (pattern matching Dart 3), bukan `try/catch`.
- Dilarang `catch (e) {}` kosong atau menelan error tanpa memetakannya ke failure.

---

## 4. Siklus TDD Ketat

Setiap perubahan perilaku wajib mengikuti urutan ini, **tanpa melompati langkah**:

1. **RED**
   - Tulis test terlebih dahulu, sebelum kode produksi.
   - Gunakan pola **AAA** dengan komentar eksplisit `// Arrange`, `// Act`, `// Assert`.
   - Jalankan test di terminal dan pastikan test **gagal** dengan alasan yang diharapkan (bukan karena typo atau error kompilasi yang tidak relevan). Tampilkan output kegagalannya.
2. **GREEN**
   - Tulis implementasi **minimal** sampai test lulus.
   - Jalankan ulang test dan pastikan seluruh test di modul lulus 100%.
3. **REFACTOR**
   - Rapikan kode tanpa mengubah perilaku.
   - Jalankan ulang test dan analyzer; semuanya harus tetap hijau.

### Isolasi test
- `domain/`: tanpa mock untuk pure business rules.
- `application/`: hanya mock **ports** memakai `mocktail`.
- `infrastructure/`: uji parsing DTO dan pemetaan error memakai mock `ApiHttpClient` atau in-memory SQLite (Drift).
- `presentation/`: widget test (`flutter_test`) dan state test (`bloc_test` atau `ProviderContainer` Riverpod).
- File test meniru struktur `lib/` dan bernama `<nama_file>_test.dart`.

---

## 5. Standar Keamanan Wajib

### Token & sesi
- Token/JWT/session hanya disimpan via `flutter_secure_storage` (Android Keystore / iOS Keychain) di balik `TokenStoragePort`.
- **Dilarang** menyimpan token di `SharedPreferences`, file plain text, atau database tanpa enkripsi.
- Interceptor `core_network` wajib menangani HTTP `401`: bersihkan sesi lokal dan picu redirect ke login.
- Login dan sinkronisasi menyertakan `deviceId` (Single Device Enforcement). Konflik perangkat dari server berarti sesi lokal langsung di-revoke.

### Local Vault (offline)
- Snapshot soal dan antrean jawaban disimpan di Drift yang **wajib terenkripsi SQLCipher (AES-256)**.
- Setelah `POST /api/attempts/[id]/submit` dikonfirmasi sukses oleh server, jalankan `clearAttemptData(attemptId)` untuk menghapus snapshot dan cache jawaban attempt tersebut.
- Jawaban yang belum tersinkron tidak boleh hilang saat offline/timeout; statusnya tetap `pending`.

### Integritas waktu
- Hitung mundur ujian **wajib** memakai `ServerDeltaTimer` (delta waktu server + monotonic clock `Stopwatch`).
- **Dilarang** memakai `DateTime.now()` perangkat untuk menghitung sisa waktu ujian.

### Anti-cheat native
- Semua fitur keamanan native (`FLAG_SECURE`, iOS `UIScreen.isCaptured`, Lock Task Mode, App Lifecycle/split-screen observer, deteksi root/jailbreak/emulator) dibungkus dalam `DeviceSecurityPort` agar bisa di-mock saat TDD.
- Setiap pelanggaran dikirim ke `POST /api/attempts/[id]/violation` dan dievaluasi oleh `StrikeEvaluationRule`.

### Jaringan & build
- Rilis hanya HTTPS (`usesCleartextTraffic="false"`). SSL pinning opsional di `core_network`.
- Build rilis wajib `--obfuscate --split-debug-info=build/debug-info`.

### Zero sensitive log
- **Dilarang** mencetak `token`, `password`, `deviceId` mentah, cookie, header `Authorization`, atau isi soal/jawaban ke `print`, `debugPrint`, `log`, logger interceptor, atau pesan error.
- Logger interceptor Dio wajib me-redact header dan body sensitif, dan nonaktif pada mode rilis.

---

## 6. Standar Kualitas & Verifikasi

Sebuah task/issue **belum boleh dinyatakan selesai** sebelum seluruh poin berikut terpenuhi dan outputnya ditunjukkan:

1. `melos run test:module <nama_package>`: seluruh test lulus.
2. `melos run analyze` (`dart analyze --fatal-infos`): nol error, nol warning, nol info.
3. Coverage layer `domain/` dan `application/` minimal **90%** (Definition of Done di `PLANNING.md`). Issue berikut punya target sendiri sesuai `docs/epic_*.md`:

   | Issue | Paket | Target coverage |
   | :--- | :--- | :--- |
   | ISSUE-02 | `core_foundation` | ≥ 95% |
   | ISSUE-06 | `feature_auth` (Login, Logout, `SingleDeviceRule`) | ≥ 95% |
   | ISSUE-09 | `feature_exams` (Daftar Ujian & Pengumuman) | ≥ 90% |
   | ISSUE-12 | `feature_attempts` (`StrikeEvaluationRule`, Start/Submit Attempt) | ≥ 95% |
   | ISSUE-16 | `feature_proctor` (Monitoring, Aksi, Rotasi Token) | ≥ 90% |

   Issue lain mengikuti baseline 90%. Skenario TDD wajib dan AC di file epic harus terpenuhi semua.
4. Tidak ada import ilegal antar `feature_*` dan tidak ada impor Flutter/Dio/Drift di `domain`/`application`.

### Konvensi kode
- `snake_case` untuk file, `PascalCase` untuk class/enum, `camelCase` untuk variabel/method.
- Manfaatkan fitur Dart 3: null safety, `sealed class`, pattern matching, `switch` exhaustive.

### Commit & Git Branching
- **Branch wajib (`dev`)**: Seluruh pekerjaan (commit, fitur, perbaikan, refactoring) **wajib dilakukan di branch `dev`**. **Dilarang** commit atau push langsung ke branch `main`.
- Perubahan ke `main` **hanya boleh melalui Pull Request (PR)** dari branch `dev`.
- Wajib **Conventional Commits**: `<type>(<scope>): <deskripsi>`.
- Type: `feat`, `fix`, `test`, `refactor`, `chore`, `docs`, `ci`, `build`, `perf`.
- Scope: nama paket/modul (`auth`, `exams`, `attempts`, `proctor`, `foundation`, `network`, `storage`, `design-system`, `app`, `melos`).
- Contoh: `test(auth): add unit tests for SingleDeviceRule`, `feat(attempts): implement offline answer sync queue`.

---

## 7. UI/UX & Design System

- Semua token warna, tipografi (`Inter`, `JetBrains Mono`), spacing (grid `4dp`), radius, dan komponen reusable mengacu ke `DESIGN.md` (root repo) dan ditempatkan di `core_design_system` (Atomic Design: Tokens → Atoms → Molecules → Organisms).
- **Dilarang** hardcode hex color, `TextStyle`, atau angka spacing langsung di halaman `feature_*`; gunakan token dari `core_design_system`.
- `core_design_system` tidak boleh bergantung pada `feature_*`.
