# Ambatron Rising

Game 2D Lane Tower Defense pada arena grid 5 x 9 menggunakan Flutter, Flame Engine, Riverpod, dan flame_audio.

## Anggota Kelompok

1. Lintang Arif Setianda (1003240023), branch: `lintang`
2. Sultan Abdul Fatah (1003240033), branch: `sultan`

Program Studi Informatika, Fakultas Ilmu Komputer, Institut Teknologi Tangerang Selatan.

## Struktur Folder dan Pembagian Tugas

```text
ambatron_rising/
├── assets/audio/                         # Sultan (SFX flame_audio)
└── lib/
    ├── main.dart                         # Bersama
    ├── core/                             # Bersama (konstanta grid 5x9 & enum)
    │   ├── constants.dart
    │   └── enums.dart
    ├── state/
    │   ├── energy_provider.dart          # Lintang
    │   ├── selected_unit_provider.dart   # Lintang
    │   ├── wave_provider.dart            # Sultan
    │   ├── game_status_provider.dart     # Sultan
    │   ├── score_provider.dart           # Sultan
    │   └── settings_provider.dart        # Sultan
    ├── screens/
    │   ├── splash_screen.dart            # Lintang
    │   ├── main_menu_screen.dart         # Lintang
    │   ├── level_selection_screen.dart   # Lintang
    │   ├── game_screen.dart              # Bersama
    │   └── settings_screen.dart          # Sultan
    ├── overlays/
    │   ├── battle_hud_overlay.dart       # Lintang
    │   ├── unit_card_bar_overlay.dart    # Lintang
    │   ├── pause_overlay.dart            # Sultan
    │   ├── game_over_overlay.dart        # Sultan
    │   └── result_overlay.dart           # Sultan
    └── game/
        ├── ambatron_game.dart            # Bersama
        ├── audio_service.dart            # Sultan
        └── components/
            ├── arena_grid_component.dart     # Lintang
            ├── defender_component.dart       # Lintang (Si Imut, Mas Fuad, Mas Faiz)
            ├── projectile_component.dart     # Lintang
            ├── enemy_component.dart          # Sultan (Amba-Droid V1, Pak Vinsen)
            └── wave_spawner_component.dart   # Sultan
```

## Menjalankan Proyek

```bash
git clone https://github.com/Lintangarif/ambatron_rising.git
cd ambatron_rising
flutter pub get
flutter run -d chrome
```
