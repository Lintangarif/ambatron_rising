import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/unit_profile.dart';
import 'battle_panel.dart';
import '../game/ambatron_game.dart';
import '../state/score_provider.dart';

class GameOverOverlay extends ConsumerWidget {
  const GameOverOverlay({
    super.key,
    required this.game,
    this.onShowResult,
    this.onRestart,
    this.onExit,
  });

  final AmbatronGame game;
  final VoidCallback? onShowResult;
  final VoidCallback? onRestart;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final score = ref.watch(scoreProvider);
    return BattlePanel(
      title: 'Game Over',
      accent: defeatColor,
      character: UnitProfile.amba,
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Penyerbu menembus Pos Merapi.'),
          const SizedBox(height: 8),
          BattleStats(
            values: {
              'Skor akhir': '${score.score}',
              'Eliminasi': '${score.enemiesDefeated}',
            },
          ),
        ],
      ),
      primaryLabel: 'Lihat hasil',
      primaryIcon: Icons.assessment_sharp,
      onPrimary: onShowResult,
      onRestart: onRestart,
      onExit: onExit,
    );
  }
}
