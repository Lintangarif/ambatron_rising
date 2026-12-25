import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/ambatron_game.dart';
import '../features/menu/menu_palette.dart';
import '../state/energy_provider.dart';
import '../state/wave_provider.dart';

class BattleHudOverlay extends ConsumerWidget {
  const BattleHudOverlay({super.key, required this.game});
  final AmbatronGame game;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      BackButton(color: menuInk, onPressed: () => Navigator.pop(context)),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pos Merapi',
              style: TextStyle(color: menuInk, fontFamily: pixel, fontSize: 20),
            ),
            Text(
              'Gelombang ${ref.watch(waveProvider).currentWave} / ${ref.watch(waveProvider).totalWaves}',
              style: const TextStyle(color: menuMuted),
            ),
          ],
        ),
      ),
      ValueListenableBuilder(
        valueListenable: game.fps,
        builder: (context, n, _) => Text(
          n > 0 ? '$n FPS' : '',
          style: const TextStyle(color: menuMuted, fontSize: 12),
        ),
      ),
      const SizedBox(width: 8),
      const Icon(Icons.bolt, color: menuAmber),
      Text(
        '${ref.watch(energyProvider)} energi',
        style: const TextStyle(color: menuAmber, fontWeight: FontWeight.bold),
      ),
    ],
  );
}
