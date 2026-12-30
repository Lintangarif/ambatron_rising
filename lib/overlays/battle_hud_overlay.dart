import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/ambatron_game.dart';
import '../features/menu/menu_palette.dart';
import '../features/menu/menu_controls.dart';
import '../state/wave_provider.dart';
import 'unit_card_bar_overlay.dart';

class BattleHudOverlay extends ConsumerWidget {
  const BattleHudOverlay({
    super.key,
    required this.game,
    this.onPause,
    this.onBack,
  });
  final AmbatronGame game;
  final VoidCallback? onPause, onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wave = ref.watch(waveProvider);
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 410;
        final small = box.maxWidth < 740 || box.maxHeight < 90;
        final back = MenuBackButton(onPressed: onBack);
        final controls = Row(
          children: [
            if (narrow) back,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Gelombang ${wave.currentWave} / ${wave.totalWaves}',
                      style: TextStyle(
                        fontFamily: !narrow && box.maxWidth < 580
                            ? null
                            : pixel,
                        color: menuInk,
                        fontSize: small ? 14 : 18,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (!narrow)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        spacing: 4,
                        children: [
                          for (var i = 0; i < wave.totalWaves; i++)
                            Expanded(
                              child: ColoredBox(
                                color: i < wave.currentWave
                                    ? menuAmber
                                    : menuBorder,
                                child: const SizedBox(height: 5),
                              ),
                            ),
                        ],
                      ),
                    ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Sisa ${wave.remainingEnemies} penyerbu',
                      style: TextStyle(
                        color: menuMuted,
                        fontSize: small ? 12 : 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: menuAmber,
                foregroundColor: menuNight,
                shape: const RoundedRectangleBorder(),
              ),
              tooltip: 'Jeda',
              onPressed: onPause,
              icon: const Icon(Icons.pause_sharp),
            ),
          ],
        );
        final deck = UnitCardBarOverlay(game: game);
        return ColoredBox(
          color: menuPanel,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: narrow
                ? Column(
                    children: [
                      SizedBox(height: 48, child: controls),
                      Expanded(child: deck),
                    ],
                  )
                : Row(
                    children: [
                      back,
                      Expanded(flex: 6, child: deck),
                      if (box.maxWidth >= 620)
                        const Spacer()
                      else
                        const SizedBox(width: 8),
                      Expanded(flex: 5, child: controls),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
