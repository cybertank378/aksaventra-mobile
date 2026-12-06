# Rencana Pengembangan — Aksaventra CBT Mobile (Flutter Modular + TDD)

Dokumen ini menjabarkan roadmap, arsitektur monorepo, strategi pengujian (TDD), dan tahapan rilis aplikasi mobile **Aksaventra CBT** yang terintegrasi dengan API backend `aksaventra-cbt`.

---

## 1. Visi & Tujuan Arsitektur
- **Modularitas Penuh**: Setiap `core` dan `feature` adalah Dart/Flutter package independen yang dikelola menggunakan **Dart Workspace + Melos**.
- **Zero Cross-Feature Coupling**: Modul fitur (`feature_*`) dilarang saling mengimpor. Integrasi hanya dilakukan pada *Composition Root* (`apps/aksaventra_mobile`).
- **Hexagonal Architecture (Ports & Adapters)**: Memisahkan domain bisnis murni dari infrastruktur (Dio, SQLite/Drift, Platform Channel).
- **Test-Driven Development (TDD)**: Setiap business rule, use case, dan adapter wajib ditulis pengujiannya terlebih dahulu (*Red → Green → Refactor*).

---

## 2. Struktur Monorepo
```text
aksaventra_mobile_workspace/
├── pubspec.yaml
├── melos.yaml
├── apps/
│   └── aksaventra_mobile/        # Composition Root (DI, Routing, App Shell)
└── packages/
    ├── core/
    │   ├── core_foundation/      # Pure Dart: Result, Failure, Timer, Base UseCase
    │   ├── core_network/         # Dio Client, Auth Interceptor, Retry, SSE Client
    │   ├── core_storage/         # Secure Storage & Offline Local Vault (Drift)
    │   └── core_design_system/   # Atomic UI Kit (Atoms, Molecules, Organisms)
    └── features/
        ├── feature_auth/         # Login, Session, Verify Exam Token, SingleDeviceRule
        ├── feature_exams/        # Student Lobby, Exam Snapshot, Announcements
        ├── feature_attempts/     # Exam Runner, Offline Sync Queue, Anti-Cheat
        └── feature_proctor/      # Proctor Monitor, Actions, Rotate Token, Chat SSE
```

---

## 3. Roadmap & Fase Pengembangan

### Fase 1 — Fondasi Workspace & Core Packages (Minggu 1–2)
- Inisialisasi Dart Workspace, Melos, dan pipeline CI (`dart analyze`, `flutter test`).
- Membangun `core_foundation` (Pure Dart) dengan coverage ≥ 95%.
- Membangun `core_network` (HTTP Client + SSE Client) dan `core_storage` (Encrypted Vault).
- Membangun `core_design_system` dengan komponen dasar (Button, Input, Card, Timer Badge, Status Chip).

### Fase 2 — Autentikasi & Lobby Siswa (Minggu 3–4)
- Implementasi `feature_auth` (`/api/auth/login`, `/logout`, `/verify-token`, `/api/users/me`).
- Implementasi `SingleDeviceRule` dan binding Device ID.
- Implementasi `feature_exams` (`/api/student/exams`, `/api/exams/[id]/snapshot`, `/api/announcements`).
- Caching snapshot soal ke Local Vault untuk kesiapan mode offline.

### Fase 3 — Exam Runner, Offline-First & Anti-Cheat (Minggu 5–7)
- Implementasi `feature_attempts` (`/api/attempts`, `/sync`, `/violation`, `/submit`).
- Mekanisme antrean sinkronisasi jawaban offline-first dengan *exponential backoff*.
- Implementasi `ServerDeltaTimer` untuk mencegah manipulasi jam perangkat.
- Integrasi Native Security Channel (Android `FLAG_SECURE`, Lock Task Mode, Lifecycle Violation Observer).

### Fase 4 — Mode Pengawas / Proctor Mobile (Minggu 8–9)
- Implementasi `feature_proctor` (`/api/proctor/[examId]/participants`, `/action`, `/rotate-token`).
- Implementasi Real-Time Proctor Chat menggunakan SSE (`/api/proctor/chat` & `/api/proctor/chat/stream`).

### Fase 5 — Integrasi App Shell, Hardening & Rilis (Minggu 10)
- Perakitan *Composition Root* (`apps/aksaventra_mobile`) dengan `GetIt` & `GoRouter`.
- Pengujian End-to-End (Integration Test), uji beban sinkronisasi offline, dan audit keamanan.
- Build rilis Android (APK/AAB) & iOS (IPA) dengan obfuscation.

---

## 4. Definition of Done (DoD)
Sebuah fitur atau modul dinyatakan selesai apabila:
1. Seluruh unit test dan widget test pada modul tersebut lulus (`melos run test:module <nama_modul>`).
2. Code coverage pada layer `domain` dan `application` minimal **90%**.
3. Lolos `dart analyze --fatal-infos` tanpa warning.
4. Tidak ada dependensi ilegal antar `feature_*`.