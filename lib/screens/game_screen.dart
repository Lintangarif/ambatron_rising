import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/menu/menu_palette.dart';
import '../game/ambatron_game.dart';
import '../game/components/arena_grid_component.dart';
import '../core/constants.dart';
import '../state/energy_provider.dart';
import '../state/selected_unit_provider.dart';
import '../overlays/battle_hud_overlay.dart';
import '../overlays/unit_card_bar_overlay.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/result_overlay.dart';
import '../overlays/pause_overlay.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});
  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      energyProvider.overrideWith(EnergyNotifier.new),
      selectedUnitProvider.overrideWith(SelectedUnitNotifier.new),
    ],
    child: const _Battle(),
  );
}

class _Battle extends ConsumerStatefulWidget {
  const _Battle();
  @override
  ConsumerState<_Battle> createState() => _BattleState();
}

class _BattleState extends ConsumerState<_Battle> {
  late final game = AmbatronGame(
    selection: () => ref.read(selectedUnitProvider),
    spend: (n) => ref.read(energyProvider.notifier).spendEnergy(n),
    earn: (n) => ref.read(energyProvider.notifier).addEnergy(n),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: menuBackground,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: (MediaQuery.sizeOf(context).height * 1.48).clamp(
                760.0,
                1180.0,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BattleHudOverlay(game: game),
                  const SizedBox(height: 8),
                  AspectRatio(
                    aspectRatio:
                        ArenaGridComponent.sceneWidth /
                        ArenaGridComponent.sceneHeight,
                    child: GameWidget<AmbatronGame>(
                      game: game,
                      overlayBuilderMap: {
                        GameConstants.pauseOverlayId: (context, g) =>
                            PauseOverlay(game: g),
                        GameConstants.gameOverOverlayId: (context, g) =>
                            GameOverOverlay(game: g),
                        GameConstants.resultOverlayId: (context, g) =>
                            ResultOverlay(game: g),
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ValueListenableBuilder(
                      valueListenable: game.hint,
                      builder: (context, value, _) =>
                          Text(value, style: const TextStyle(color: menuMuted)),
                    ),
                  ),
                  UnitCardBarOverlay(game: game),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
