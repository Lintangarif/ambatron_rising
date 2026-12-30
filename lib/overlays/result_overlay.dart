import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/enums.dart';
import '../core/unit_profile.dart';
import '../features/menu/menu_palette.dart';
import 'battle_panel.dart';
import '../game/ambatron_game.dart';
import '../state/game_status_provider.dart';
import '../state/score_provider.dart';
import '../state/wave_provider.dart';

class ResultOverlay extends ConsumerWidget {
  const ResultOverlay({
    super.key,
    required this.game,
    this.onRestart,
    this.onExit,
  });

  final AmbatronGame game;
  final VoidCallback? onRestart;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final won = ref.watch(gameStatusProvider) == GameStatus.won;
    final score = ref.watch(scoreProvider);
    final wave = ref.watch(waveProvider);
    return BattlePanel(
      title: won ? 'Kemenangan' : 'Kekalahan',
      accent: won ? menuAmber : defeatColor,
      character: won ? UnitProfile.siImut : UnitProfile.pakVinsen,
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BattleStats(
            values: {
              'Skor akhir': '${score.score}',
              'Eliminasi': '${score.enemiesDefeated}',
              'Gelombang selesai':
                  '${wave.completedWaves} / ${wave.totalWaves}',
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                won ? Icons.emoji_events_sharp : Icons.flag_sharp,
                size: 20,
                color: won ? menuAmber : defeatColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  won
                      ? 'Penjaga Pos Merapi'
                      : 'Bertahan hingga gelombang ${wave.currentWave}.',
                ),
              ),
            ],
          ),
        ],
      ),
      primaryLabel: 'Mulai ulang',
      primaryIcon: Icons.refresh_sharp,
      onPrimary: onRestart,
      onExit: onExit,
    );
  }
}
