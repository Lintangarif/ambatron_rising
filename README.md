# Ambatron Rising

Game 2D Lane Tower Defense pada arena grid 5 x 9 menggunakan Flutter, Flame Engine, Riverpod, dan flame_audio.

## Anggota Kelompok

1. Lintang Arif Setianda (1003240023), branch: `lintang`
2. Sultan Abdul Fatah (1003240033), branch: `sultan`

Program Studi Informatika, Fakultas Ilmu Komputer, Institut Teknologi Tangerang Selatan.

## Status implementasi Sultan (Orang 2, Sesi 11–13)

- **Musuh & gelombang:** Amba-Droid V1 (tiga varian armor) dan Pak Vinsen Kurir Gelap, `RectangleHitbox`, serangan berkala 1 detik ke penghadang, breach kiri memicu kalah, serta `WaveSpawnerComponent` dengan tiga gelombang sesuai proposal (persiapan 8 detik, jarak spawn 5 detik, jeda antargelombang 5 detik).
- **UI & state:** Pause (Lanjutkan, Mulai ulang, Keluar), Game Over (Lihat hasil, Mulai ulang, Menu), Result menang/kalah (skor, eliminasi, gelombang selesai, pencapaian), Settings (sakelar SFX, volume 0–100%, tampilan FPS), serta provider `waveProvider`, `gameStatusProvider`, `scoreProvider`, `settingsProvider`.
- **Audio:** `AudioService` memakai `flame_audio` dengan SFX WAV orisinal (`place_unit.wav`, `enemy_defeated.wav`, `wave_start.wav`, `victory.wav`, `defeat.wav`) dan BGM loop orisinal (`bgm_menu.wav`, `bgm_battle_wave1.wav`, `bgm_battle_wave2.wav`, `bgm_battle_wave3.wav` yang makin cepat dan tegang tiap gelombang, serta `bgm_victory.wav` dan `bgm_defeat.wav` saat menang/kalah). BGM berganti otomatis mengikuti menu, gelombang, dan hasil akhir, bisa dimatikan dan diatur volumenya di Settings; web unlock audio pada interaksi pertama. Kegagalan audio tidak menghentikan permainan.
- **Siklus sesi:** Jeda dari HUD atau saat fokus hilang, restart lewat rute `/game` baru (provider sesi segar, energi 100, gelombang 1, skor 0), keluar ke `/menu` tanpa Splash.
- **Verifikasi:** `flutter analyze` bersih; 24 tes lulus (`flutter test`), termasuk regresi spawner, dua hit pada musuh terakhir, satu breach, serangan musuh, proyektil, audio tiruan termasuk BGM, overlay, pause/restart/keluar, dan pengaturan. Build web release berhasil dan alur nyata diverifikasi di Chrome lokal: menu → Settings → Pos Merapi → arena → penempatan Si Imut → Pause → lanjut/keluar → Game Over → Lihat hasil → Mulai ulang.
- **Keterbatasan mesin:** Android SDK tidak terpasang di mesin ini, sehingga `flutter build apk` belum dijalankan. Rekaman video final Sultan belum dibuat.

## Demo bagian Lintang

- [Video demo Sesi 11 (MP4, 14 detik)](docs/demo/demo-sesi11-lintang.mp4) khusus menampilkan pemilihan arena **Pos Merapi**, grid 5 × 9, validasi penolakan petak terisi dan energi kurang, penempatan tiga pembela (Si Imut, Mas Faiz, Mas Fuad), produksi energi berkala, serta proyektil Mas Faiz.
- [Video demo lengkap Sesi 10–11 (MP4, 30 detik)](docs/demo/demo-lintang.mp4) memperlihatkan alur mulai dari Splash, Main Menu, pemilihan Pos Merapi, hingga arena pembela di web. Logika gelombang, musuh serta layar Sesi 12–13 sudah diimplementasikan oleh Sultan di branch `sultan`.

## Panduan tim

Sultan bisa membuka folder repo di editor AI lalu menyalin pesan berikut. AI perlu akses file dan terminal. [Panduan lengkap](AGENTS.md) memuat aturan permainan, urutan pengerjaan, parameter unit dan enam skenario uji dari proposal.

> Saya Sultan, Orang 2. Selesaikan seluruh bagian saya untuk Sesi 11–13 sampai Ambatron Rising bisa dimainkan dari awal sampai menang, kalah, lihat hasil dan main ulang. Cek Git dan lindungi perubahan lokal. Jalankan `git fetch origin` dan baca `git show origin/main:AGENTS.md`. Gunakan branch sultan dan ikuti langkah sinkronisasi di panduan. Baca AGENTS.md terbaru sampai akhir, periksa kode yang ada dan langsung implementasikan semua tahap Sultan. Pertahankan kontribusi Lintang. Uji BB-01 sampai BB-06, perbaiki kegagalan, buat build yang tersedia, rekam demo final dan laporkan bukti serta kendala. Lanjutkan sampai kriteria selesai terpenuhi atau ada hambatan konkret.

Untuk menyiapkan branch sendiri, ikuti [sinkronisasi Git](AGENTS.md#melanjutkan-dari-github). Saat sudah berada di branch sultan, pull biasa mengikuti branch itu. Merge origin/main juga diperlukan untuk mengambil hasil tim yang lebih baru.

## Menjalankan Proyek

```bash
git clone https://github.com/Lintangarif/ambatron_rising.git
cd ambatron_rising
flutter pub get
flutter run -d chrome
```
