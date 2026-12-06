# Spesifikasi Keamanan — Aksaventra CBT Mobile

Dokumen ini menetapkan standar keamanan aplikasi mobile untuk mencegah kecurangan ujian (anti-cheat), kebocoran soal, dan penyalahgunaan sesi API.

---

## 1. Keamanan Autentikasi & Sesi
- **Secure Token Storage**: JWT / Session Token disimpan menggunakan Android Keystore dan iOS Keychain (`flutter_secure_storage`). Dilarang menyimpan token di `SharedPreferences` atau plain text.
- **Single Device Enforcement**: Setiap permintaan login dan sinkronisasi menyertakan `deviceId` unik yang dihasilkan dan diikat ke perangkat. Jika server mendeteksi konflik perangkat, sesi lokal langsung di-revoke.
- **Auto-Logout & Token Expiry**: Interceptor pada `core_network` wajib menangkap HTTP `401 Unauthorized`, membersihkan sesi lokal, dan mengarahkan pengguna ke halaman login.

---

## 2. Proteksi Data Lokal (Offline Vault)
- **Enkripsi Snapshot Soal**: Snapshot soal yang diunduh dari `/api/exams/[id]/snapshot` dan disimpan di Drift/SQLite **wajib dienkripsi** (AES-256 via SQLCipher) agar tidak dapat dibaca meski perangkat dalam kondisi *rooted*.
- **Pembersihan Otomatis (Zero Residual Data)**: Setelah `POST /api/attempts/[id]/submit` berhasil dikonfirmasi server, seluruh data snapshot soal dan cache jawaban pada Local Vault untuk `attemptId` tersebut harus segera dihapus.

---

## 3. Keamanan Lingkungan Ujian (Anti-Cheat Native)
Seluruh fitur anti-cheat dibungkus dalam `DeviceSecurityPort` agar tetap dapat diuji secara TDD.
- **Anti-Screenshot & Screen Recording**:
  - Android: Mengaktifkan `WindowManager.LayoutParams.FLAG_SECURE` saat masuk `ExamWorkspacePage`.
  - iOS: Mendeteksi `UIScreen.isCaptured` dan menampilkan layar blur/overlay pelanggaran jika screen recording aktif.
- **App Lifecycle & Split-Screen Detection**:
  - Mendeteksi transisi `AppLifecycleState.inactive`, `paused`, atau `detached` serta perubahan ukuran layar (split-screen/floating window).
  - Setiap pelanggaran langsung dicatat ke `POST /api/attempts/[id]/violation` dan dievaluasi oleh `StrikeEvaluationRule`.
- **Kiosk / Lock Task Mode (Android)**: Mendukung penguncian layar (Screen Pinning / Lock Task Mode) selama ujian berlangsung.
- **Deteksi Integritas Perangkat**: Mendeteksi perangkat *rooted* / *jailbroken*, emulator, dan mode *mock location* / *developer options* sesuai kebijakan ujian.

---

## 4. Keamanan Jaringan & Integritas Waktu
- **TLS / HTTPS Only**: Menonaktifkan cleartext traffic pada build rilis (`usesCleartextTraffic="false"`).
- **Certificate Pinning**: Mendukung SSL Pinning opsional pada `core_network` untuk mencegah serangan Man-in-the-Middle (MitM) di jaringan lokal sekolah.
- **Anti-Tampering Timer**: Durasi ujian dihitung menggunakan `ServerDeltaTimer` (selisih waktu server dengan *monotonic clock* perangkat / `Stopwatch`), sehingga mengubah jam sistem Android/iOS tidak akan menambah waktu ujian.

---

## 5. Keamanan Build Rilis
- Build produksi wajib menggunakan obfuscation dan split debug info:
  ```bash
  flutter build apk --release --obfuscate --split-debug-info=build/debug-info
  ```
- Seluruh log sensitif (`token`, `password`, isi soal) wajib dinonaktifkan pada mode rilis.