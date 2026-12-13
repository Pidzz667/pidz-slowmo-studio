# PIDZX Game Booster

Project Flutter Android. Build APK dilakukan melalui GitHub Actions, jadi tidak perlu Android Studio atau komputer lokal.

## Cara pakai lewat HP
1. Buat repository GitHub bernama `pidzx-game-booster`.
2. Upload semua isi ZIP ini ke root repository, pertahankan folder `.github/workflows/`.
3. Pastikan branch bernama `main`.
4. Buka tab Actions, pilih `Build PIDZX APK`, tekan `Run workflow`.
5. Tunggu sampai selesai (centang hijau).
6. Buka hasil workflow, bagian Artifacts, unduh `PidzX-APK`.
7. Ekstrak ZIP artifact lalu instal `app-release.apk`.

## Catatan
- Package Free Fire biasa: `com.dts.freefireth`
- Package Free Fire MAX: `com.dts.freefiremax`
- Launcher membuka aplikasi jika paket tersebut terpasang.
- Android membatasi aplikasi pihak ketiga mengubah sensitivitas sentuh atau membersihkan cache game lain.
- Aplikasi ini tidak menjamin FPS atau persentase headshot.
