# Panduan tim Ambatron Rising

Game tower defense lima jalur dengan Flutter, Flame dan Riverpod. Buka proyek dari direktori yang berisi `pubspec.yaml`. Sumber pembagian peran adalah dokumen kuliah *Pembagian Tugas Proyek Game Flutter dan Flame*. Peta di bawah ini membedakan modul yang sudah bisa didemokan dari pekerjaan sesi berikutnya.

## Mulai dari Sesi 10

Jalankan `flutter pub get`, lalu `flutter run -d chrome`. Aplikasi membuka Splash di rute `/`. Tunggu 2,8 detik atau tekan **Lewati** untuk masuk ke `/menu`. Menu menampilkan poster tim. Pemain memimpin pembela sejak awal. Ketuk kartu di Arsip unit untuk melihat statistik dan animasi. Profil bersama menu dan komponen Flame berada di lib/core/unit_profile.dart. Di ponsel, gulir untuk menjangkau seluruh kartu. **Mulai** menuju `/levels` dan **Pengaturan** menuju `/settings`. Pilih **Pos Merapi → Masuk arena** untuk memulai sesi pertahanan baru. Settings masih halaman sementara milik Sultan.

| Sesi | Cakupan | Status serah terima |
| --- | --- | --- |
| 10 | Splash, Main Menu, kartu dan preview karakter | Bisa didemokan di web |
| 11 | Level Selection dan Gameplay | Jalur Lintang siap: level, grid, HUD energi, kartu, tiga pembela dan proyektil. Spawner serta logika musuh menunggu Sultan. |
| 12 | Pause dan Game Over | Overlay sudah terdaftar. Hubungkan dengan status dan siklus hidup permainan. |
| 13 | Result dan Settings | Lengkapi skor, pencapaian dan pengaturan. |
| 14–16 | Presentasi ZMeet | Siapkan demo sesuai peran masing-masing. |

## Struktur kode

| Lokasi | Isi dan titik masuk |
| --- | --- |
| `lib/main.dart`, `lib/core/` | Rute, ProviderScope, enum dan konstanta yang dipakai bersama |
| `lib/features/menu/` | SplashScreen, MainMenuScreen, palet menu, RosterPoster untuk ilustrasi tim dan OutpostSky untuk latar Splash |
| `lib/characters/` | `roster.dart` memetakan nama, peran, pose dan sheet. `character_sprite.dart` menampilkan frame di Flutter. |
| `lib/screens/` | Layar level, permainan dan pengaturan. GameScreen menghubungkan GameWidget dengan overlay Flutter. |
| `lib/game/`, `lib/game/components/` | AmbatronGame, layanan audio, grid, pembela, proyektil, musuh dan spawner. AmbaWalkComponent memuat animasi Amba untuk Flame. |
| `lib/overlays/`, `lib/state/` | HUD, kartu unit, pause, game over, hasil dan provider Riverpod |
| `test/` | Navigasi, arsip unit, tata letak sempit dan pemuatan tiga animasi Amba |

## Aset karakter

Poster menu ada di `assets/images/menu/roster-poster.webp`. Ilustrasi ini ditampilkan utuh agar ketujuh karakter terlihat. Galeri dan arena memakai sprite sheet yang terpisah.

Sheet aktif berada di `assets/images/characters/`. Path berikut relatif terhadap folder tersebut.

| Karakter | Sprite aktif |
| --- | --- |
| Si Imut | `si_imut/idle.png` |
| Mas Fuad | `mas_fuad/guard.png` |
| Mas Faiz | `mas_faiz/shoot.png` |
| Amba-Droid V1 | `amba/standard/walk.png` |
| Amba Helm Merah | `amba/red_helmet/walk.png` |
| Amba Heavy Hijau | `amba/green_heavy/walk.png` |
| Pak Vinsen Kurir Gelap | `pak_vinsen/run.png` |

Tiga armor Amba adalah variasi visual dari satu jenis musuh. Game design menetapkan dua jenis musuh utama, Amba dan Pak Vinsen. Pertahankan tampilan wajah Amba pada tiga sheet aktif. Pembela menghadap kanan dan penyerbu menghadap kiri.

Setiap sheet menu berisi empat frame persegi berjajar horizontal. Gunakan sampling piksel terdekat agar sprite tetap tajam. Saat mengganti path, perbarui `pubspec.yaml`, katalog karakter dan, untuk Amba, pemetaan `AmbaArmor`. Flutter memuat dari `assets/images/`, sedangkan kunci di `Flame.images.load` relatif terhadap folder itu. Referensi dan versi lama tersimpan per karakter di `art/characters/`, di luar bundle aplikasi. Font Silkscreen beserta lisensinya ada di `assets/fonts/`. Efek suara tim ada di `assets/audio/` saat ditambahkan.

## Pembagian tugas

| Penanggung jawab | Implementasi | Pengujian dan presentasi |
| --- | --- | --- |
| Lintang Arif Setianda, Orang 1, branch `lintang` | Setup proyek, Splash, Main Menu, Level Selection, HUD dan kartu unit. Grid 5 × 9 dan validasi petak, Si Imut penghasil energi, Mas Fuad penghadang, Mas Faiz penembak, proyektil. Provider energi dan unit terpilih. | Uji performa dengan target 60 FPS dan buat build final Android serta web. Tampilkan halaman awal, grid, tiga pembela dan hasil ukur. |
| Sultan Abdul Fatah, Orang 2, branch `sultan` | Amba dan Pak Vinsen, tiga gelombang, RectangleHitbox, menang/kalah saat musuh lolos ke kiri, pause dan reset arena. Pause, Game Over, Result, Settings. Provider gelombang, status, skor dan pengaturan. | Integrasikan efek suara melalui flame_audio, jalankan BB-01 sampai BB-06 dan rekam video final. Tampilkan gelombang, empat layar, audio dan hasil pengujian. |
| Bersama | Integrasi GameScreen, AmbatronGame, rute dan kontrak pada `lib/core/`. Sepakati perubahan kontrak sebelum mengerjakan dua sisi integrasi. | Uji alur lengkap setelah menggabungkan modul. |

## Melanjutkan dari GitHub

`main` memuat hasil integrasi tim. Untuk komputer baru, clone repo lalu masuk ke folder aplikasi. Lingkungan yang dipakai untuk memeriksa Sesi 10 adalah Flutter stable 3.47.7, Dart 3.13.5 dan target Chrome. Versi dependensi tim tersimpan di `pubspec.lock`.

```sh
git clone https://github.com/Lintangarif/ambatron_rising.git
cd ambatron_rising
```

Untuk melanjutkan sebagai Sultan, mulai dari working tree bersih dan ambil hasil integrasi terbaru. Pada clone baru, `git switch sultan` otomatis mengikuti `origin/sultan`.

```sh
git fetch origin
git switch sultan
git merge origin/main
```

Lintang melanjutkan pekerjaan di `lintang`. Untuk sesi berikutnya, push perubahan ke branch masing-masing lalu buka pull request ke `main` agar rekan dapat meninjau integrasi.

## Titik mulai Sesi 11

Pos Merapi adalah arena pertama. Jalankan dari Splash, buka Menu → Mulai → Masuk arena. Pilih Si Imut dan ketuk kolom belakang, lalu tempatkan Mas Faiz dan Mas Fuad saat energi cukup. Ketuk ulang petak terisi untuk memeriksa penolakan tanpa biaya. Keluar dan masuk lagi untuk memulai sesi baru dengan 100 energi.

| Modul | Kontrak untuk integrasi |
| --- | --- |
| `lib/screens/game_screen.dart` | Scope energi dan pilihan unit baru per sesi. HUD dan kartu berada di luar kanvas. GameWidget tetap menyediakan slot overlay pause, game over dan result untuk Sultan. |
| `lib/game/components/arena_grid_component.dart` | Area penempatan 720 × 400, petak 80 × 80, indeks baris 0–4 dan kolom 0–8. Gunakan `cellCenter(row, col)` untuk pusat jalur dan petak. Spawn penyerbu di sisi kanan. Kamera mencakup 190 unit tambahan di atas grid untuk siluet kota. Ilustrasi assets/images/arena/pos-merapi.webp dirender sekali ke Picture bersama marka lantai. |
| `lib/game/ambatron_game.dart` | Memiliki grid, komponen dan peta `cells` dengan kunci (baris, kolom). Saat pembela mati, lepaskan komponen serta entri petaknya. Penempatan menolak koordinat di luar grid, petak terisi, dan energi kurang. |
| `lib/game/components/defender_component.dart` | Pembela memiliki HP dan hitbox. Si Imut menghasilkan 25 energi tiap 4 detik, Mas Faiz menembak ke kanan tiap 1,4 detik, Mas Fuad memiliki 300 HP. Arena menambah 10 energi tiap 5 detik agar pemain tetap bisa membangun setelah menghabiskan energi awal. Interval ini nilai awal untuk playtest. |
| `lib/game/components/projectile_component.dart` | Satu proyektil mengurangi 25 HP satu EnemyComponent lalu menghilang. Sultan menangani eliminasi, skor, perilaku musuh saat bertemu penghadang, dan syarat akhir permainan. |
| `lib/overlays/` | HUD membaca energi, gelombang dari waveProvider dan rata-rata update Flame per dua detik. Sultan menghubungkan tombol jeda setelah Pause tersedia. |

**Langkah pertama Sultan.** Pasang AmbaWalkComponent sebagai visual AmbaDroidComponent, hubungkan gerak penyerbu ke jalur grid dan uji satu Amba sebelum memasang spawner. Tugas Sesi 12–13, reset arena dan audio tetap mengikuti pembagian di atas.

## Pemeriksaan sebelum integrasi

```sh
flutter pub get
flutter analyze
flutter test
flutter build web --release
```

Untuk perubahan visual, jalankan aplikasi dari Splash, pilih ketujuh kartu dan periksa menu pada lebar ponsel. Untuk perubahan sheet Amba, tes Flame di `test/amba_walk_test.dart` memeriksa urutan frame, ukuran dan pengulangan animasi.
