# Panduan tim Ambatron Rising

Game tower defense lima jalur dengan Flutter, Flame dan Riverpod. Buka proyek dari direktori yang berisi `pubspec.yaml`. Sumber pembagian peran adalah dokumen kuliah *Pembagian Tugas Proyek Game Flutter dan Flame*. Peta di bawah ini membedakan modul yang sudah bisa didemokan dari pekerjaan sesi berikutnya.

## Mulai dari Sesi 10

Jalankan `flutter pub get`, lalu `flutter run -d chrome`. Aplikasi membuka Splash di rute `/`. Tunggu 2,8 detik atau tekan **Lewati** untuk masuk ke `/menu`. Pilih salah satu dari tujuh kartu untuk mengganti sprite dan peran di panggung. Di ponsel, gulir untuk menjangkau seluruh kartu. **Mulai** menuju `/levels` dan **Pengaturan** menuju `/settings`. Kedua tujuan ini masih halaman sementara.

| Sesi | Cakupan | Status serah terima |
| --- | --- | --- |
| 10 | Splash, Main Menu, kartu dan preview karakter | Bisa didemokan di web |
| 11 | Level Selection dan Gameplay | Lanjutkan dari halaman level dan GameWidget yang sudah terdaftar. Arena, unit dan gelombang perlu diintegrasikan. |
| 12 | Pause dan Game Over | Overlay sudah terdaftar. Hubungkan dengan status dan siklus hidup permainan. |
| 13 | Result dan Settings | Lengkapi skor, pencapaian dan pengaturan. |
| 14–16 | Presentasi ZMeet | Siapkan demo sesuai peran masing-masing. |

## Struktur kode

| Lokasi | Isi dan titik masuk |
| --- | --- |
| `lib/main.dart`, `lib/core/` | Rute, ProviderScope, enum dan konstanta yang dipakai bersama |
| `lib/features/menu/` | SplashScreen, MainMenuScreen, palet menu dan pelukis latar pixel OutpostSky |
| `lib/characters/` | `roster.dart` memetakan nama, peran, pose dan sheet. `character_sprite.dart` menampilkan frame di Flutter. |
| `lib/screens/` | Layar level, permainan dan pengaturan. GameScreen menghubungkan GameWidget dengan overlay Flutter. |
| `lib/game/`, `lib/game/components/` | AmbatronGame, layanan audio, grid, pembela, proyektil, musuh dan spawner. AmbaWalkComponent memuat animasi Amba untuk Flame. |
| `lib/overlays/`, `lib/state/` | HUD, kartu unit, pause, game over, hasil dan provider Riverpod |
| `test/` | Navigasi, seleksi kartu, tata letak sempit dan pemuatan tiga animasi Amba |

## Aset karakter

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

Di akhir Sesi 10, `/menu` → **Mulai** → `/levels` berhenti pada tulisan **Level Selection**. Rute `/game` sudah membuat satu `AmbatronGame` di `GameScreen.initState`. Metode `AmbatronGame.onLoad` belum menambahkan komponen dan kelima overlay masih mengembalikan `SizedBox.shrink()`. Ketujuh kartu menu berfungsi sebagai galeri. Pemilihan unit saat bertarung memakai `selectedUnitProvider`.

| Siapa | Mulai di sini | Cara mengecek hasil pertama |
| --- | --- | --- |
| Lintang | Sambungkan pilihan level di `lib/screens/level_selection_screen.dart` ke `/game`. Isi `lib/game/components/arena_grid_component.dart` dan pasang grid di `AmbatronGame.onLoad`. Untuk penempatan pembela, gunakan `UnitType.cost` dan `EnergyNotifier.spendEnergy` yang sudah ada. | Dari menu, pilih level dan masuk ke arena 5 × 9. Setelah kartu unit tersambung, pasang satu pembela di petak kosong. Coba lagi di petak yang sama dan pastikan energi hanya terpotong sekali. |
| Sultan | Mulai dari `lib/game/components/enemy_component.dart`. `AmbaDroidComponent` dan `PakVinsenComponent` sudah memiliki statistik serta mewarisi hitbox. Pasang visual `AmbaWalkComponent` pada Amba dan gerakkan komponen induknya. Lanjutkan di `wave_spawner_component.dart` untuk spawn per jalur dan hubungkan hitungan gelombang ke `waveProvider`. | Uji satu Amba di satu jalur Flame. Setelah waktu permainan maju, koordinat x mengecil, y tetap, serta sprite dan hitbox mengikuti posisi induk. Pengujian komponen ini bisa dilakukan sebelum layar level milik Lintang selesai. |

Saat menyatukan pekerjaan, gunakan ukuran arena dan posisi pusat jalur dari grid yang sama untuk penempatan, spawn dan proyektil. Sepakati siapa yang memasang grid dan spawner di `lib/game/ambatron_game.dart`. Konstanta jumlah jalur, kolom, gelombang, energi awal dan biaya unit tersedia di `lib/core/constants.dart`.

## Pemeriksaan sebelum integrasi

```sh
flutter pub get
flutter analyze
flutter test
flutter build web --release
```

Untuk perubahan visual, jalankan aplikasi dari Splash, pilih ketujuh kartu dan periksa menu pada lebar ponsel. Untuk perubahan sheet Amba, tes Flame di `test/amba_walk_test.dart` memeriksa urutan frame, ukuran dan pengulangan animasi.
