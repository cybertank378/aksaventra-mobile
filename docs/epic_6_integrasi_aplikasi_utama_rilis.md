# Epic 6: Integrasi Aplikasi Utama & Rilis (`apps/aksaventra_mobile`)

Fokus Epic ini adalah merakit seluruh modul independen menjadi satu aplikasi utuh, menjalankan pengujian End-to-End, dan menyiapkan build rilis yang aman.

---

## ISSUE-19: Composition Root, Dependency Injection & Modular Routing
- **Target Package**: `apps/aksaventra_mobile`
- **Dependensi**: ISSUE-08, ISSUE-11, ISSUE-15, ISSUE-18
- **Deskripsi**: Merakit seluruh modul `core_*` dan `feature_*` menggunakan `GetIt` dan `GoRouter` (termasuk route guard berdasarkan role `STUDENT` vs `PROCTOR` / `ADMIN`).
- **Kriteria Penerimaan (AC)**:
  - [ ] Alur end-to-end Login → Lobby → Exam Workspace → Submit berjalan mulus.
  - [ ] Route guard mencegah akun Siswa mengakses rute Proctor dan sebaliknya.

---

## ISSUE-20: Integration Testing, Security Hardening & Release Build
- **Target Package**: `apps/aksaventra_mobile`
- **Dependensi**: ISSUE-19
- **Deskripsi**: Menjalankan integration test alur utama (termasuk simulasi mode pesawat / offline-to-online), audit `sekurity.md`, dan konfigurasi build rilis ter-obfuscate.
- **Kriteria Penerimaan (AC)**:
  - [ ] `melos run analyze && melos run test:unit` lulus 100% di seluruh paket.
  - [ ] Build rilis (`--obfuscate --split-debug-info`) berhasil dibuat dan diverifikasi di perangkat fisik.