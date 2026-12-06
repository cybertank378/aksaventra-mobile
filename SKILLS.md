# Kompetensi & Standar Teknis Tim — Aksaventra CBT Mobile

Dokumen ini berisi daftar keahlian teknis, konvensi kode, dan pola arsitektur yang wajib dikuasai dan diterapkan oleh developer yang mengerjakan proyek ini.

---

## 1. Tech Stack & Tooling
- **Bahasa & Framework**: Dart 3.x (Null Safety, Sealed Classes, Pattern Matching), Flutter 3.x.
- **Monorepo Management**: Dart Workspace + **Melos**.
- **State Management**: Riverpod (atau Bloc) yang terisolasi di dalam layer `presentation` masing-masing modul.
- **Dependency Injection**: `get_it` (hanya dirakit di `apps/aksaventra_mobile`).
- **Networking**: `dio` (REST API + Interceptor) dan HTTP Stream Client untuk Server-Sent Events (SSE).
- **Local Storage**: `drift` (SQLite) + `sqlcipher` (enkripsi database lokal) + `flutter_secure_storage`.
- **Routing**: `go_router` dengan modular route registration.
- **Testing (TDD)**: `flutter_test`, `mocktail`, `bloc_test` / `riverpod` ProviderContainer testing.

---

## 2. Aturan Arsitektur (Hexagonal & Modular)
Setiap modul fitur (`feature_*`) wajib mematuhi struktur 4 layer berikut:
1. **`domain/`**: Pure Dart. Berisi `entities`, `ports` (abstract interface), dan `rules`. Dilarang mengimpor `dio`, `drift`, atau `flutter/material.dart`.
2. **`application/`**: Pure Dart. Berisi `usecases` yang mengorkestrasi `ports` dan `rules`, selalu mengembalikan `Result<T, AppFailure>`.
3. **`infrastructure/`**: Implementasi konkret dari `ports` (`adapters`, `dto`, mapper JSON).
4. **`presentation/`**: State notifier, halaman (`pages`), dan widget khusus fitur yang memanfaatkan `core_design_system`.

---

## 3. Standar Test-Driven Development (TDD)
- **Siklus Wajib**: `RED` (tulis test yang gagal) → `GREEN` (tulis kode minimal agar test lulus) → `REFACTOR` (rapikan kode tanpa merusak test).
- **Pola Penulisan Test**: Gunakan struktur **Arrange – Act – Assert (AAA)**.
- **Test Isolation**:
  - Test di `domain/` tidak boleh menggunakan mock jika hanya menguji pure logic/rules.
  - Test di `application/` hanya boleh me-mock `ports` menggunakan `mocktail`.
  - Test di `infrastructure/` menguji parsing DTO dan pemetaan error HTTP menggunakan mock `ApiHttpClient`.

---

## 4. Konvensi Kode & Git
- **Naming Convention**: `snake_case` untuk nama file, `PascalCase` untuk class/enum, `camelCase` untuk variabel/method.
- **Error Handling**: Dilarang melempar exception mentah ke layer `presentation`. Semua kegagalan harus dibungkus dalam `Failure(AppFailure)`.
- **Commit Message**: Mengikuti standar **Conventional Commits** (`feat(attempts): ...`, `test(auth): ...`, `fix(network): ...`, `chore(melos): ...`).