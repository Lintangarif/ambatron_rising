# Ambatron Rising

Game 2D Lane Tower Defense pada arena grid 5 x 9 menggunakan Flutter, Flame Engine, Riverpod, dan flame_audio.

## Anggota Kelompok

1. Lintang Arif Setianda (1003240023), branch: `lintang`
2. Sultan Abdul Fatah (1003240033), branch: `sultan`

Program Studi Informatika, Fakultas Ilmu Komputer, Institut Teknologi Tangerang Selatan.

## Demo bagian Lintang

[Video demo pembela (MP4)](docs/demo/demo-lintang.mp4) memperlihatkan Splash, menu, pemilihan Pos Merapi, penempatan tiga jenis pembela, produksi energi dan tembakan Mas Faiz. Arena berjalan di web. Logika gelombang, musuh serta layar Sesi 12–13 dilanjutkan oleh Sultan.

## Panduan tim

Lihat [AGENTS.md](AGENTS.md) untuk struktur kode dan aset, pembagian tugas Lintang dan Sultan, status tiap sesi, serta alur integrasi Git.

Untuk melanjutkan sebagai Sultan, ikuti [langkah sinkronisasi branch](AGENTS.md#melanjutkan-dari-github) lalu buka [titik mulai Sesi 11](AGENTS.md#titik-mulai-sesi-11). Contoh pesan pertama untuk AI di folder repo:

> Saya Sultan, lanjutkan Sesi 11 di branch `sultan`. Baca AGENTS.md, cek status Git dan sinkronkan dengan main sesuai panduan. Kerjakan langkah pertama saya sampai satu Amba berjalan ke kiri pada satu jalur dengan sprite dan hitbox yang mengikuti. Jalankan tes dan laporkan hasilnya.

## Menjalankan Proyek

```bash
git clone https://github.com/Lintangarif/ambatron_rising.git
cd ambatron_rising
flutter pub get
flutter run -d chrome
```
