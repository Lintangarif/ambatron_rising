import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../game/ambatron_game.dart';
import '../overlays/battle_hud_overlay.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/pause_overlay.dart';
import '../overlays/result_overlay.dart';
import '../overlays/unit_card_bar_overlay.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final AmbatronGame _game;

  @override
  void initState() {
    super.initState();
    _game = AmbatronGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<AmbatronGame>(
        game: _game,
        initialActiveOverlays: const [
          GameConstants.battleHudOverlayId,
          GameConstants.unitCardBarOverlayId,
        ],
        overlayBuilderMap: {
          GameConstants.battleHudOverlayId: (context, game) =>
              BattleHudOverlay(game: game),
          GameConstants.unitCardBarOverlayId: (context, game) =>
              UnitCardBarOverlay(game: game),
          GameConstants.pauseOverlayId: (context, game) =>
              PauseOverlay(game: game),
          GameConstants.gameOverOverlayId: (context, game) =>
              GameOverOverlay(game: game),
          GameConstants.resultOverlayId: (context, game) =>
              ResultOverlay(game: game),
        },
      ),
    );
  }
}
