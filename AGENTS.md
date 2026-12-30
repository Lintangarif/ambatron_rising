# Ambatron Rising | Panduan implementasi untuk tim dan agen AI

## Baca dulu

**Tujuan Sultan (Orang 2)** saat diminta menuntaskan game adalah membawa pemain dari Splash sampai bisa menang, kalah, melihat hasil, mengubah pengaturan dan bermain ulang. Kerjakan Sesi 11, 12, 13 secara berurutan sampai [kriteria selesai](#kriteria-selesai). Setiap tahap punya tes kecil untuk mendeteksi kesalahan sebelum lanjut. Jika pemilik meminta lingkup yang lebih sempit, ikuti lingkup itu.

**Konteks mandiri.** Buka root yang berisi `pubspec.yaml`. Panduan ini merangkum proposal UTS Ambatron Rising (terutama bagian 3.3 dan Tabel 3.5), dokumen Pembagian Tugas Game Flutter dan Flame, serta keputusan tim. Semua path relatif terhadap root. Cukup gunakan editor, terminal, Git, Flutter dan Chrome. AI yang tidak otomatis membaca AGENTS.md perlu diminta membuka file ini. PDF, plugin desain, riwayat chat dan folder komputer Lintang bersifat opsional.

**Aturan permainan.** Single player luring, status di memori, satu arena Pos Merapi. Pemain selalu mengatur pertahanan di kiri. Arsip unit di menu hanya untuk membaca profil. Tempatkan pembela dengan memilih kartu dalam arena lalu mengetuk petak. Penyerbu masuk dari kanan. Satu penyerbu hidup lolos melewati sisi kiri berarti kalah. Bersihkan tiga gelombang untuk menang. Pertahankan Bahasa Indonesia, seni piksel dan nama karakter tim.

**Mulai kerja.** Periksa [branch dan alat](#melanjutkan-dari-github), baca tabel status, lalu cocokkan dengan kode terkini. Baseline pembela adalah commit `1e5d097`. Bila Sultan sudah mengerjakan sebagian, uji yang sudah ada dan lanjutkan bagian yang kurang. Hindari menimpa perubahan lokal. Gunakan teks [perintah siap salin](README.md#panduan-tim) jika butuh instruksi awal.

**Urutan baca untuk konteks terbatas.** Baca bagian ini, [kontrak teknis](#kontrak-teknis), lalu satu tahap implementasi beserta file terkait. Jalankan tes tahap tersebut. Sebelum berganti sesi AI, catat di ringkasan kerja nama branch, tahap terakhir yang lulus, file berubah, kegagalan yang bisa diulang, dan langkah berikutnya. Gunakan [daftar uji](#uji-penerimaan) saat semua tahap tersambung.

## Mulai dari Sesi 10

Jalankan `flutter pub get`, lalu `flutter run -d chrome`. Aplikasi membuka Splash di rute `/`. Tunggu 2,8 detik atau tekan **Lewati** untuk masuk ke `/menu`. Menu menampilkan poster tim. Pemain memimpin pembela sejak awal. Ketuk kartu di Arsip unit untuk melihat statistik dan animasi. Profil bersama menu dan komponen Flame berada di lib/core/unit_profile.dart. Di ponsel, gulir untuk menjangkau seluruh kartu. **Mulai** menuju `/levels` dan **Pengaturan** menuju `/settings`. Pilih **Pos Merapi → Masuk arena** untuk memulai sesi pertahanan baru. Di arena, pemain bisa menjeda, melanjutkan, mulai ulang, keluar ke menu, melihat Game Over/Result, dan mengubah SFX, volume, serta tampilan FPS di Settings.

| Sesi | Cakupan | Status serah terima |
| --- | --- | --- |
| 10 | Splash, Main Menu, kartu dan preview karakter | Bisa didemokan di web |
| 11 | Level Selection dan Gameplay | Selesai: grid, tiga pembela, proyektil, Amba/Pak Vinsen, RectangleHitbox, tiga gelombang, menang/kalah, skor, SFX. |
| 12 | Pause dan Game Over | Selesai: jeda dari HUD/fokus hilang, resume, Game Over, restart rute baru, keluar ke menu tanpa Splash. |
| 13 | Result dan Settings | Selesai: Result menang/kalah dengan skor, eliminasi, gelombang selesai dan pencapaian; Settings SFX, volume, tampilan FPS; audio `flame_audio` dengan WAV lokal. |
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

Poster menu ada di `assets/images/menu/roster-poster.webp`. Ilustrasi ini ditampilkan utuh agar ketujuh karakter terlihat. Galeri dan arena memakai sheet karakter yang sama melalui pemuat Flutter dan Flame.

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

Untuk checkout yang sudah ada, mulai di sini. Cek apakah origin menunjuk ke repo tim dan tinjau perubahan lokal sebelum berpindah branch.

```sh
git status --short --branch
git remote -v
git fetch origin
git switch sultan
git merge --ff-only origin/sultan
git merge --ff-only origin/main
git status --short --branch
git log -1 --oneline
```

Pada clone baru, Git biasanya membuat branch lokal dari `origin/sultan`. Jika pelacakan otomatis gagal dan branch lokal belum ada, gunakan `git switch --track origin/sultan`. Di branch Sultan, `git pull` biasa hanya mengikuti upstream Sultan. Perintah kedua untuk merge mengambil kode pembela dan panduan terbaru dari main. Jika checkout sudah memakai main dan hanya ingin membaca panduan, cukup `git pull --ff-only origin main` di main.

Jika fast-forward gagal, lihat `git log --oneline --graph --decorate --all -20`. Bila branch lokal sudah memuat commit tujuan, lanjutkan. Jika riwayat bercabang, simpan pekerjaan lokal dan lakukan merge biasa dari branch terkait ke sultan. Selesaikan konflik dengan mempertahankan kedua kontribusi. Minta keputusan pemilik jika pilihan perilakunya bertentangan. Hindari reset paksa, force push dan pembuangan file lokal. Hentikan rangkaian perintah Git saat salah satunya gagal.

```sh
flutter --version
flutter doctor -v
flutter devices
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Gunakan Flutter dengan Dart yang memenuhi `^3.13.5`, serta versi paket di `pubspec.lock`. Suite saat ini berisi 24 tes (`flutter test`), mencakup navigasi, arsip unit, tata letak sempit, animasi Amba, penempatan pembela, spawner tiga gelombang, musuh, proyektil, audio tiruan termasuk BGM, overlay, pengaturan, serta pause/restart/keluar. Catat kegagalan awal sebelum mengubah kode. Bila Chrome tidak terdeteksi, gunakan `flutter run -d web-server` dan buka alamat yang tercetak. Android memerlukan SDK dan perangkat atau emulator tersendiri. Lanjutkan tes web meskipun toolchain Android belum tersedia.

## Titik mulai Sesi 11

Pos Merapi adalah arena pertama. Jalankan dari Splash, buka Menu → Mulai → Masuk arena. Pilih Si Imut dan ketuk kolom belakang, lalu tempatkan Mas Faiz dan Mas Fuad saat energi cukup. Ketuk ulang petak terisi untuk memeriksa penolakan tanpa biaya. Keluar dan masuk lagi untuk memulai sesi baru dengan 100 energi.

| Modul | Kontrak untuk integrasi |
| --- | --- |
| `lib/screens/game_screen.dart` | Scope energi dan pilihan unit baru per sesi. HUD dan kartu berada di luar kanvas. GameWidget tetap menyediakan slot overlay pause, game over dan result untuk Sultan. |
| `lib/game/components/arena_grid_component.dart` | Area penempatan 720 × 400 (`x: 0..720`, `y: 0..400`), petak 80 × 80, indeks baris 0–4 dan kolom 0–8. Gunakan `cellCenter(row, col)` untuk pusat jalur dan petak. Benteng piksel Pos Merapi berdiri langsung di sisi kiri di belakang kolom 0 (`x: -176..0`), cakrawala Merapi di atas (`y: -96..0`), dan jalur masuk penyerbu di kanan (`x: 720..784`). Spawn penyerbu di sisi kanan (`x >= widthPx`) dan anggap lolos ke Pos Merapi saat melewati `x <= 0`. Seluruh latar digambar real pixel art ke Picture sekali tanpa gambar tempelan. |
| `lib/game/ambatron_game.dart` | Memiliki grid, komponen, `cells`, `enemies`, spawner tunggal dan callback status/skor/gelombang/audio. Saat pembela mati, lepaskan komponen serta entri petaknya. Penempatan menolak koordinat di luar grid, petak terisi, energi kurang, dan saat tidak playing. `resetArena()` tersedia; restart UI memakai rute `/game` baru dengan scope provider baru. |
| `lib/game/components/defender_component.dart` | Pembela memiliki HP, `takeDamage`, hitbox, dan callback kematian sekali. Si Imut menghasilkan 25 energi tiap 4 detik, Mas Faiz menembak ke kanan tiap 1,4 detik, Mas Fuad memiliki 300 HP. Arena menambah 10 energi tiap 5 detik. |
| `lib/game/components/projectile_component.dart` | Satu proyektil mengurangi 25 HP satu EnemyComponent lewat `takeDamage` lalu menghilang. Eliminasi, skor, serangan musuh ke penghadang, breach kiri, dan syarat menang/kalah ditangani di `AmbatronGame` dan `EnemyComponent`. |
| `lib/overlays/` | HUD membaca energi, gelombang, sisa musuh, FPS (mengikuti Settings) dan tombol jeda/kembali. Kartu unit dan penempatan diblokir saat jeda/selesai. Pause, Game Over, dan Result menampilkan paling banyak satu overlay. |

## Kontrak teknis

Di bawah ini, nama berkas Dart relatif terhadap `lib/`. Periksa implementasi sebelum menambah kelas. Pertahankan satu sumber data per nilai.

| Berkas atau simbol | Perilaku saat serah terima dan titik sambung |
| --- | --- |
| `main.dart` | `ProviderScope → AmbatronApp → MaterialApp`. Rute /, /menu, /levels, /game dan /settings sudah ada. Satu arena dengan tiga gelombang. |
| `screens/game_screen.dart` | `GameScreen` mengisolasi provider sesi (energi, unit terpilih, gelombang, status playing awal, skor) dan mempertahankan Settings di scope aplikasi. `_BattleState` menyimpan satu `late final game`, `AudioService`, observer siklus hidup, dan fungsi transisi tunggal untuk status, engine, overlay, serta navigasi restart/keluar. |
| `game/ambatron_game.dart` | `AmbatronGame` memakai `HasCollisionDetection`, `world`, kamera tetap, callback `selection`, `spend`, `earn`, `status`, `onEnemyDefeated`, `onWaveStarted`, `onWaveCleared`, `onPlayerWon`, `onPlayerLost`, `onDefenderPlaced`, `hint`, `fps`, `cells`, `enemies`, dan `spawner`. |
| `core/constants.dart`, `core/enums.dart`, `core/unit_profile.dart` | Ambil biaya dari `UnitType.cost`, statistik dari `UnitProfile`, total gelombang dan kunci overlay dari `GameConstants`. Gunakan `EnemyType` dan `GameStatus` yang ada. |
| `game/components/enemy_component.dart` | Dua subkelas `AmbaDroidComponent` (tiga armor) dan `PakVinsenComponent` dengan HP, kecepatan, damage, RectangleHitbox, visual 4 frame, serang berkala 1 detik per penghadang, `takeDamage` sekali, breach kiri sekali, dan callback `isPlaying`. |
| `game/components/amba_walk_component.dart` | `AmbaWalkComponent` adalah visual anak dengan anchor bottomCenter dan enum `AmbaArmor.standard/redHelmet/greenHeavy`. Gerakkan induknya. Pak Vinsen memakai pola sprite serupa dari `pak_vinsen/run.png`. |
| `game/components/wave_spawner_component.dart` | `WaveSpawnerComponent` memakai jadwal deterministik 3 gelombang (persiapan 8 detik, jarak spawn 5 detik, jeda antargelombang 5 detik), melaporkan jumlah awal gelombang, dan hanya menandai gelombang bersih setelah antrean habis dan tidak ada musuh hidup. Dipasang sekali ke world. |
| `overlays/battle_hud_overlay.dart`, `overlays/unit_card_bar_overlay.dart` | HUD, tombol kembali, petunjuk dan kartu berada di luar GameWidget. Overlay Flame hanya menutupi kanvas. Kartu dan penempatan langsung di `place` diblokir saat status bukan playing. |
| `overlays/pause_overlay.dart`, `game_over_overlay.dart`, `result_overlay.dart` | Ketiganya kini UI lengkap dengan tombol Lanjutkan, Mulai ulang, Keluar, Lihat hasil, Menu. Result menampilkan status menang/kalah, skor, eliminasi, gelombang selesai (`completedWaves`) dan pencapaian faktual. Tampilkan paling banyak satu overlay ini dalam satu waktu. |
| `screens/settings_screen.dart`, `game/audio_service.dart` | Settings memuat sakelar SFX, slider volume SFX, sakelar Musik latar, slider volume musik, sakelar Tampilkan FPS, dan tombol kembali; semua kontrol berfungsi. `AudioService` (provider aplikasi) memuat SFX `place_unit.wav`, `enemy_defeated.wav`, `wave_start.wav`, `victory.wav`, `defeat.wav` serta BGM loop `bgm_menu.wav`, tiga tingkat ketegangan `bgm_battle_wave1.wav`, `bgm_battle_wave2.wav`, `bgm_battle_wave3.wav`, musik kemenangan `bgm_victory.wav`, dan musik kekalahan `bgm_defeat.wav` via `flame_audio`, membaca preferensi terbaru, unlock pada gesture pertama di web, dan menelan kegagalan audio. |

### Data unit yang harus cocok dengan Arsip

| Unit | HP | Energi | Kecepatan dunia/detik | Aksi |
| --- | ---: | ---: | ---: | --- |
| Si Imut | 100 | 50 | 0 | +25 energi tiap 4 detik |
| Mas Fuad | 300 | 75 | 0 | Menghalangi laju penyerbu di jalurnya |
| Mas Faiz | 120 | 100 | 0 | Proyektil ke kanan, kecepatan 260, 25 damage, satu sasaran |
| Amba-Droid V1, termasuk dua armor lain | 100 | — | 35 | 15 damage per serangan |
| Pak Vinsen Kurir Gelap | 60 | — | 75 | 12 damage per serangan |

### Riverpod dan siklus sesi

Provider ada di `state/`. Pakai `ref.watch` untuk tampilan dan `ref.read(...notifier)` untuk aksi. Injeksi callback dari widget ke simulasi seperti alur energi yang sudah ada. Kirim event hanya saat ada perubahan, hindari penulisan provider di dalam build atau setiap frame.

| Provider | API tersedia | Aturan |
| --- | --- | --- |
| `energyProvider` | addEnergy, spendEnergy, reset | Mulai 100. Spend hanya sekali setelah petak valid. |
| `selectedUnitProvider` | select, clear | Mulai null. Hanya tiga pembela. |
| `waveProvider` | setWave(wave, remainingEnemies), decrementEnemy, reset | Mulai gelombang 1. Saat jadwal dimulai, isi jumlah seluruh musuh gelombang termasuk yang belum muncul. Kurangi sekali ketika musuh mati. |
| `gameStatusProvider` | setStatus, reset | Nilai awal menu. Masuk arena menjadi playing. Reset provider sendirian mengembalikan menu. |
| `scoreProvider` | addEnemyDefeated(points: ...), reset | Awal skor dan enemiesDefeated nol. Bawaan 100 poin per eliminasi. |
| `settingsProvider` | toggleSfx, toggleBgm, setSfxVolume | Volume 0–1. Pertahankan pengaturan lintas pertandingan selama aplikasi terbuka. |

Tambahkan override sesi untuk wave, status dan skor di scope GameScreen atau reset secara eksplisit pada setiap awal sesi. Tetap gunakan scope aplikasi untuk settings. Pastikan overlay dan HUD membaca scope pertandingan yang sama. Jadikan satu fungsi sebagai pengendali transisi status, engine dan overlay. Lepas listener, timer dan referensi saat game keluar agar callback lama tidak menyentuh widget yang sudah ditutup.

## Sesi 11 | Pertempuran

### 1. Satu jalur dahulu

1. Tentukan ukuran nonnol dan anchor musuh sebelum hitbox dibuat. Untuk anchor tengah, gunakan pusat baris dari `ArenaGridComponent.cellCenter(row, 0).y`. Jika visual anak memakai bottomCenter, titik kakinya di lokal (lebar/2, tinggi). Panggil implementasi onLoad induk.
2. Tempatkan musuh di tepi kanan dunia permainan (`x >= ArenaGridComponent.widthPx`). Tambahkan ke `game.world` seperti pembela dan proyektil. Benteng Pos Merapi berada di x negatif (`-176..0`) dan cakrawala di y negatif (`-96..0`). Jangan tambahkan offset latar ke koordinat jalur.
3. Pakai `position.x -= speed * dt` ketika bebas dan status playing. Gunakan sheet jalan Amba yang menghadap kiri serta sheet lari Pak Vinsen. Untuk Vinsen, hitung ukuran frame dari gambar aktual. Pertahankan empat frame horizontal dan sampling piksel terdekat.
4. Periksa satu Amba lalu satu Vinsen. Keduanya mendekati sisi kiri, y tetap dan visual mengikuti hitbox. Ulangi pada baris pertama serta terakhir setelah ukuran jendela berubah.

### 2. Kontak, HP dan eliminasi

- Saat musuh bertemu pembela hidup di baris sama, hentikan geraknya dan serang berkala memakai waktu simulasi. Mulai uji dengan satu serangan per detik. Cegah serangan per frame dan kontak lintas baris. Mas Fuad harus bisa menahan Pak Vinsen.
- Saat HP pembela habis, hapus dari world dan `cells[(row, col)]`. Cocokkan identitas penghuni sebelum menghapus agar unit baru tidak ikut terhapus. Hentikan produksi atau tembakan pembela lama. Bebaskan musuh yang menargetkannya.
- `ProjectileComponent.onCollisionStart` sudah mengurangi HP dan menandai proyektil spent. Jika membuat metode takeDamage, pindahkan pengurangan ke sana dan panggil satu kali. Pertahankan satu sasaran per proyektil.
- Tangani kematian musuh satu kali meski dua proyektil tiba bersamaan. Tandai selesai sebelum menjadwalkan penghapusan, lepas dari daftar aktif, perbarui skor dan jumlah tersisa, lalu putar SFX. Pembersihan saat restart atau keluar tidak memberi poin.
- Musuh yang HP-nya sudah nol tidak boleh menyerang atau memicu kalah. Satu musuh hidup yang lolos di x kiri mengakhiri sesi segera. Konsisten gunakan batas hitbox, uji agar memasuki petak paling kiri saja belum menyebabkan kalah.

### 3. Tiga gelombang

Urutan sesuai proposal. Angka waktu dan baris di bawah adalah contoh awal agar AI bisa langsung membuat jadwal deterministik yang bisa diuji. Atur ulang sesudah mencoba bermain. Baris bernomor 0 sampai 4 dari atas.

| Gelombang | Komposisi | Contoh kemunculan berurutan |
| --- | --- | --- |
| 1 | Amba | Amba 2, Amba 2, Amba 1 |
| 2 | Pak Vinsen | Vinsen 1, Vinsen 2, Vinsen 3 |
| 3 | Campuran | Amba 0, Vinsen 2, Amba 4, Vinsen 1, Amba 3 |

Mulai uji dengan persiapan 8 detik, jarak spawn 5 detik dan jeda antargelombang 5 detik. Tunjukkan jalur ancaman berikutnya bila perlu supaya pemain dapat bereaksi. Variasikan armor Amba dari tiga visual aktif. Uji kemenangan tanpa cheat atau perubahan energi lewat debugger. Jika terlalu sulit, beri waktu persiapan lebih panjang atau kurangi tekanan gelombang awal sebelum mengubah harga pembela.

Gunakan timer Flame atau akumulasi dt yang mengikuti engine. Pastikan hanya satu jadwal aktif. Gelombang bersih jika antrean habis **dan** tidak ada penyerbu hidup. Jangan naik gelombang saat ada jeda kosong di antara dua spawn. Selesaikan event kematian dan penerobosan sebelum memeriksa kemenangan. Bila ada penerobosan valid pada frame yang sama, kalah diprioritaskan. Gelombang terakhir bersih memicu won satu kali.

## Sesi 12 | Jeda dan akhir pertandingan

| Dari | Aksi | Hasil wajib |
| --- | --- | --- |
| playing | Jeda dari HUD atau keluar fokus saat bermain | paused, engine berhenti, tampil Pause. Energi, serangan, gerak, proyektil dan jadwal membeku. |
| paused | Lanjutkan | Tutup Pause, kembali playing dan resume sekali. Waktu jeda tidak dihitung sebagai waktu simulasi. |
| playing | Penyerbu lolos | lost, hentikan simulasi, tampil Game Over, simpan skor terakhir. |
| playing | Gelombang ketiga bersih | won, hentikan simulasi, tampil Result dengan pesan kemenangan. |
| lost | Lihat hasil | Buka Result dengan penanda kalah, skor dan pencapaian aktual. |
| paused, lost atau won | Mulai ulang | Pertandingan baru, satu grid dan satu spawner, energi 100, unit kosong, pilihan null, skor 0, gelombang 1, status playing. |
| paused, lost atau won | Keluar ke menu | Lepaskan sesi. Kembali ke /menu tanpa menumpuk arena atau membuka Splash lagi. |

Hubungkan tombol kembali pada HUD dan tombol Back sistem ke alur yang konsisten. Hindari cara kembali yang melewati konfirmasi saat bermain. Gunakan API pauseEngine/resumeEngine dan kontrol input bersama. Ketika keluar dari tab, cegah game langsung melaju saat pengguna kembali. Tangani ketukan ganda pada Lanjutkan, Keluar dan Mulai ulang.

Pilih satu strategi restart. Cara sederhana adalah mengganti rute permainan dengan GameScreen baru beserta scope baru. Jika memakai `resetArena()` di instance lama, kosongkan komponen dinamis, pemilih, sel, antrean, target, timer, counter dan overlay. Pertahankan tepat satu sumber pemulihan energi dasar. Pastikan semua jalur restart memakai implementasi yang sama dan hilangkan stub kosong yang tersisa.

## Sesi 13 | Hasil, pengaturan dan suara

- Result menampilkan status menang/kalah, skor, jumlah eliminasi, gelombang yang benar-benar selesai dan pencapaian. Gunakan fakta sesi, misalnya penghargaan mempertahankan Pos Merapi hanya saat won. Bedakan gelombang yang sedang berjalan dari gelombang yang selesai. Sediakan Mulai ulang dan Menu.
- Settings dibuka dari menu, memiliki tombol kembali, sakelar efek suara dan pengatur volume yang langsung bekerja. Untuk pengaturan permainan, contoh yang bisa diterapkan adalah tampil/sembunyikan FPS HUD. Tambahkan nilai pada SettingsState beserta copyWith dan notifier jika memakai opsi ini. Jangan menampilkan kontrol BGM yang tidak menghasilkan perubahan.
- Integrasikan flame_audio lewat AudioService. Gunakan dua SFX pendek lokal untuk penempatan sukses dan eliminasi. Periksa aset yang tersedia dahulu. Jika belum ada, buat efek nonmusik orisinal sendiri, misalnya klik mekanis dan letupan digital pendek dalam format WAV. Simpan di `assets/audio/` dan sertakan dalam commit. Hindari ketergantungan file di luar repo.
- Preload sekali, perhatikan batasan autoplay web dan gunakan interaksi pengguna pertama untuk membuka audio bila diperlukan. Baca preferensi terbaru saat memutar suara. Pastikan penempatan ditolak, pause, reset dan keluar tidak memicu suara sukses. Kegagalan audio tidak boleh merusak alur permainan.
- Ikuti `features/menu/menu_palette.dart`, font Silkscreen untuk judul, teks isi terbaca dan sprite tajam. Gunakan tombol yang jelas pada layar sentuh dan desktop. Periksa overlay pada kanvas kecil, teks besar, orientasi mendatar dan layar 320 × 568. Pastikan tombol utama tetap dapat dijangkau lewat scroll jika ruang terbatas.

## Uji penerimaan

Jalankan semua skenario di aplikasi. Tabel ini adalah rencana uji berdasarkan Tabel 3.5 proposal. Saat mencatat hasil, tulis platform, langkah, hasil aktual, bukti, dan status lulus/gagal/belum diuji untuk setiap baris.

| ID | Langkah | Hasil yang harus terlihat |
| --- | --- | --- |
| BB-01 | Coba kartu 50, 75, 100 pada petak kosong, terisi dan saat energi kurang. | Biaya dan SFX hanya sekali pada penempatan sah. Penolakan mempertahankan saldo dan penghuni. |
| BB-02 | Pasang Si Imut di awal. Bandingkan perubahan energi sebelum dan sesudah detik keempat serta kelima. | +25 dari tiap Si Imut tiap 4 detik, terpisah dari +10 setiap 5 detik sejak sesi dimulai. |
| BB-03 | Letakkan Faiz di belakang Fuad. Biarkan musuh mendekat. Uji dua musuh berdekatan dan satu di baris sebelah. | Fuad menghentikan laju, proyektil mengenai satu target. HP turun, eliminasi dan SFX terjadi sekali. Petak pembela mati dapat dipakai lagi. |
| BB-04 | Bersihkan tiap gelombang, termasuk jeda sebelum sisa musuh muncul. | HUD mengikuti 1 → 2 → 3. Muncul Amba, Vinsen, lalu kombinasi. Tidak ada spawn tambahan setelah selesai. |
| BB-05 | Jeda minimal 6 detik ketika ada proyektil dan Si Imut. Coba Lanjutkan, Mulai ulang dan Keluar dalam sesi terpisah. | Simulasi dan input beku saat jeda. Lanjut dari posisi semula. Restart tiga kali tidak menggandakan energi atau jadwal. Keluar menuju menu. |
| BB-06 | Biarkan satu jalur tanpa penjaga sampai musuh lolos. Ulangi dan menangkan ketiga gelombang. | Game Over pada kekalahan dan hasil kemenangan pada sukses. Skor final stabil dan kedua alur bisa diulang. |

### Tes otomatis dan build

Pertahankan cakupan `test/amba_walk_test.dart`, `test/defender_placement_test.dart` dan `test/widget_test.dart`. Tes menu saat ini mencari teks sementara Settings. Saat halaman berubah, perbarui assertion untuk memeriksa kontrol yang benar-benar dipakai. Tambahkan regresi untuk jadwal kosong sementara, dua hit pada musuh terakhir, satu kebocoran, skor sekali, jeda dan restart. Pakai dt terkendali dan sumber audio tiruan pada tes. Untuk animasi loop, gunakan pump berdurasi terbatas.

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
flutter build apk --release
```

Format hanya Dart yang diubah dengan dart format. Verifikasi hasil web melalui server HTTP lokal, misalnya `python -m http.server 8765 --bind 127.0.0.1 --directory build/web`. Uji ulang dengan jaringan eksternal dimatikan. APK umumnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Jika Android SDK hilang, laporkan output flutter doctor dan status APK secara terpisah. Pada mesin Lintang saat serah terima, web sudah dibangun dan SDK Android belum tersedia.

Target performa tim 60 FPS dengan anggaran sekitar 16,67 ms per frame. Ambil sampel saat gelombang ramai pada web dan perangkat Android, laporkan perangkat, mode build, durasi dan frame lambat. Angka FPS di HUD hanya rata-rata update Flame. Gunakan profiler atau Performance Overlay untuk bukti waktu render. Jangan menyimpulkan hasil perangkat lain dari satu browser.

## Kriteria selesai

- [ ] Delapan tampilan dapat dicapai lewat navigasi normal. Mulai dari Splash, cek Arsip, Settings, level, arena, Pause, Game Over dan Result. Uji menu kembali tanpa rute ganda.
- [ ] Pemain bisa kalah, menang, melihat hasil, mengulang dan keluar. Ketiga gelombang dan dua musuh aktif. BB-01 sampai BB-06 memiliki hasil aktual.
- [ ] SFX dapat didengar, dikecilkan dan dimatikan. Aset konsisten setelah clone baru. Tidak ada placeholder pada alur utama.
- [ ] Analisis, tes, build dan pengukuran performa dilaporkan sesuai bukti. Bedakan fitur selesai, tes yang belum dijalankan dan kendala alat.
- [ ] Rekam video final Sultan dari aplikasi yang berjalan. Tunjukkan ketiga gelombang, kedua lawan, Pause, hasil kalah dan menang, pengaturan serta audio. Gunakan nama terpisah dari `docs/demo/demo-lintang.mp4`. Sertakan tautan atau lokasi bukti dan laporan pengujian.
- [ ] Perbarui tabel status di awal file ini dan README setelah implementasi. Hapus instruksi lama yang sudah bertentangan. Periksa git status, git diff dan git diff --check. Sertakan hanya kode, aset, tes dan dokumen yang dimaksud.
- [ ] Saat Sultan meminta publikasi, commit di `sultan`, push dengan `git push -u origin sultan`, lalu ajukan PR ke `main` sesuai alur tim. Cantumkan hasil tes, bukti visual, konflik dan sisa pekerjaan. Laporkan branch dan SHA yang benar-benar terverifikasi.

Jika konteks atau akses alat terbatas, laporkan tahap terakhir yang teruji dan perintah untuk mengulang pemeriksaan. AI dengan akses baca saja membutuhkan lingkungan yang dapat mengedit dan menjalankan proyek untuk menyelesaikan implementasi.
