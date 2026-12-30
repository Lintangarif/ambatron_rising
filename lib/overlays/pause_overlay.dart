import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/unit_profile.dart';
import '../state/wave_provider.dart';
import 'battle_panel.dart';
import '../game/ambatron_game.dart';

class PauseOverlay extends ConsumerWidget {
  const PauseOverlay({
    super.key,
    required this.game,
    this.onResume,
    this.onRestart,
    this.onExit,
  });

  final AmbatronGame game;
  final VoidCallback? onResume;
  final VoidCallback? onRestart;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wave = ref.watch(waveProvider);
    return BattlePanel(
      title: 'Jeda',
      character: UnitProfile.masFuad,
      details: Text(
        'Pos Merapi  •  Gelombang ${wave.currentWave} / ${wave.totalWaves}',
      ),
      primaryLabel: 'Lanjutkan',
      primaryIcon: Icons.play_arrow_sharp,
      onPrimary: onResume,
      onRestart: onRestart,
      exitLabel: 'Keluar',
      onExit: onExit,
    );
  }
}
