import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import '../features/menu/menu_palette.dart';
import '../game/ambatron_game.dart';
import '../game/audio_service.dart';
import '../game/components/arena_grid_component.dart';
import '../game/components/enemy_component.dart';
import '../state/audio_provider.dart';
import '../state/energy_provider.dart';
import '../state/game_status_provider.dart';
import '../state/remove_mode_provider.dart';
import '../state/score_provider.dart';
import '../state/selected_unit_provider.dart';
import '../state/settings_provider.dart';
import '../state/wave_provider.dart';
import '../overlays/battle_hud_overlay.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/result_overlay.dart';
import '../overlays/pause_overlay.dart';

class _BattleStatusNotifier extends GameStatusNotifier {
  @override
  GameStatus build() => GameStatus.playing;
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});
  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      energyProvider.overrideWith(EnergyNotifier.new),
      selectedUnitProvider.overrideWith(SelectedUnitNotifier.new),
      waveProvider.overrideWith(WaveNotifier.new),
      gameStatusProvider.overrideWith(_BattleStatusNotifier.new),
      scoreProvider.overrideWith(ScoreNotifier.new),
      removeModeProvider.overrideWith(RemoveModeNotifier.new),
    ],
    child: const _Battle(),
  );
}

class _Battle extends ConsumerStatefulWidget {
  const _Battle();
  @override
  ConsumerState<_Battle> createState() => _BattleState();
}

class _BattleState extends ConsumerState<_Battle> with WidgetsBindingObserver {
  late final AmbatronGame game;
  late final AudioService _audio;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audio = ref.read(audioServiceProvider);
    unawaited(_audio.preload());
    final settings = ref.read(settingsProvider);
    _audio.playBgm(
      AudioService.battleForWave(1),
      enabled: settings.bgmEnabled,
      volume: settings.bgmVolume,
    );
    game = AmbatronGame(
      selection: () => ref.read(selectedUnitProvider),
      spend: (n) => ref.read(energyProvider.notifier).spendEnergy(n),
      earn: (n) => ref.read(energyProvider.notifier).addEnergy(n),
      status: () => ref.read(gameStatusProvider),
      onDefenderPlaced: _playPlaceSfx,
      removalMode: () => ref.read(removeModeProvider),
      onDefenderRemoved: _handleDefenderRemoved,
      onEnemyDefeated: _handleEnemyDefeated,
      onWaveStarted: _handleWaveStarted,
      onWaveCleared: _handleWaveCleared,
      onPlayerLost: () => _transition(GameStatus.lost),
      onPlayerWon: () => _transition(GameStatus.won),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _playPlaceSfx() {
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    _audio.playPlaceUnit(
      enabled: settings.sfxEnabled,
      volume: settings.sfxVolume,
    );
  }

  void _handleDefenderRemoved() {
    if (!mounted) return;
    ref.read(removeModeProvider.notifier).disable();
    ref.read(selectedUnitProvider.notifier).clear();
  }

  void _handleEnemyDefeated(EnemyComponent enemy) {
    if (!mounted) return;
    ref.read(scoreProvider.notifier).addEnemyDefeated();
    ref.read(waveProvider.notifier).decrementEnemy();
    final settings = ref.read(settingsProvider);
    _audio.playEnemyDefeated(
      enabled: settings.sfxEnabled,
      volume: settings.sfxVolume,
    );
  }

  void _playEndBgm(AudioTrack track) {
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    _audio.playBgm(
      track,
      enabled: settings.bgmEnabled,
      volume: settings.bgmVolume,
    );
  }

  void _handleWaveStarted(int wave, int remainingEnemies) {
    if (!mounted) return;
    ref.read(waveProvider.notifier).setWave(wave, remainingEnemies);
    final settings = ref.read(settingsProvider);
    _audio.playBgm(
      AudioService.battleForWave(wave),
      enabled: settings.bgmEnabled,
      volume: settings.bgmVolume,
    );
    _audio.playWaveStart(
      enabled: settings.sfxEnabled,
      volume: settings.sfxVolume,
    );
  }

  void _handleWaveCleared(int wave) {
    if (!mounted) return;
    ref.read(waveProvider.notifier).completeWave();
  }

  void _showOverlay(String? id) {
    game.overlays.remove(GameConstants.pauseOverlayId);
    game.overlays.remove(GameConstants.gameOverOverlayId);
    game.overlays.remove(GameConstants.resultOverlayId);
    if (id != null) game.overlays.add(id);
  }

  /// Single controller for status, engine pause/resume, selection and overlay.
  void _transition(GameStatus next) {
    if (!mounted) return;
    final current = ref.read(gameStatusProvider);
    switch (next) {
      case GameStatus.playing:
        if (current != GameStatus.paused) return;
        ref.read(gameStatusProvider.notifier).setStatus(GameStatus.playing);
        _showOverlay(null);
        game.resumeEngine();
      case GameStatus.paused:
        if (current != GameStatus.playing) return;
        ref.read(gameStatusProvider.notifier).setStatus(GameStatus.paused);
        ref.read(selectedUnitProvider.notifier).clear();
        ref.read(removeModeProvider.notifier).disable();
        game.pauseEngine();
        _showOverlay(GameConstants.pauseOverlayId);
      case GameStatus.lost:
        if (current != GameStatus.playing) return;
        ref.read(gameStatusProvider.notifier).setStatus(GameStatus.lost);
        ref.read(selectedUnitProvider.notifier).clear();
        ref.read(removeModeProvider.notifier).disable();
        game.pauseEngine();
        _playEndBgm(AudioTrack.defeat);
        _showOverlay(GameConstants.gameOverOverlayId);
      case GameStatus.won:
        if (current != GameStatus.playing) return;
        ref.read(gameStatusProvider.notifier).setStatus(GameStatus.won);
        ref.read(selectedUnitProvider.notifier).clear();
        ref.read(removeModeProvider.notifier).disable();
        game.pauseEngine();
        _playEndBgm(AudioTrack.victory);
        _showOverlay(GameConstants.resultOverlayId);
      case GameStatus.menu:
        ref.read(gameStatusProvider.notifier).setStatus(GameStatus.menu);
        ref.read(selectedUnitProvider.notifier).clear();
        ref.read(removeModeProvider.notifier).disable();
        game.pauseEngine();
        _showOverlay(null);
    }
  }

  void _showResultFromGameOver() {
    if (!mounted) return;
    if (ref.read(gameStatusProvider) != GameStatus.lost) return;
    _showOverlay(GameConstants.resultOverlayId);
  }

  void _restartMatch() {
    if (_navigating || !mounted) return;
    _navigating = true;
    game.pauseEngine();
    Navigator.of(context).pushReplacementNamed('/game');
  }

  void _exitToMenu() {
    if (_navigating || !mounted) return;
    _navigating = true;
    game.pauseEngine();
    ref.read(gameStatusProvider.notifier).reset();
    Navigator.of(context).pushNamedAndRemoveUntil('/menu', (route) => false);
  }

  void _handleBack() {
    if (!mounted) return;
    switch (ref.read(gameStatusProvider)) {
      case GameStatus.playing:
        _transition(GameStatus.paused);
      case GameStatus.paused:
        _transition(GameStatus.playing);
      case GameStatus.won:
      case GameStatus.lost:
      case GameStatus.menu:
        _exitToMenu();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (mounted && ref.read(gameStatusProvider) == GameStatus.playing) {
        _transition(GameStatus.paused);
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      _handleBack();
    },
    child: Scaffold(
      backgroundColor: menuNight,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final narrow = box.maxWidth < 410;
            final short = box.maxHeight < 480;
            final hudHeight =
                (box.maxHeight * .16).clamp(76.0, 128.0) + (narrow ? 48 : 0);
            final hintHeight = narrow
                ? 44.0
                : short
                ? 24.0
                : 36.0;
            const ratio =
                ArenaGridComponent.sceneWidth / ArenaGridComponent.sceneHeight;
            final width = ((box.maxHeight - hudHeight - hintHeight) * ratio)
                .clamp(narrow ? box.maxWidth : 410.0, box.maxWidth);
            return DecoratedBox(
              decoration: BoxDecoration(
                image: box.maxHeight > box.maxWidth
                    ? const DecorationImage(
                        image: AssetImage(
                          'assets/images/arena/pos-merapi.webp',
                        ),
                        fit: BoxFit.cover,
                        opacity: .36,
                      )
                    : null,
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: hudHeight,
                          child: BattleHudOverlay(
                            game: game,
                            onPause: () => _transition(GameStatus.paused),
                            onBack: _handleBack,
                          ),
                        ),
                        AspectRatio(
                          aspectRatio: ratio,
                          child: GameWidget<AmbatronGame>(
                            game: game,
                            overlayBuilderMap: {
                              GameConstants.pauseOverlayId: (context, g) =>
                                  PauseOverlay(
                                    game: g,
                                    onResume: () =>
                                        _transition(GameStatus.playing),
                                    onRestart: _restartMatch,
                                    onExit: _exitToMenu,
                                  ),
                              GameConstants.gameOverOverlayId: (context, g) =>
                                  GameOverOverlay(
                                    game: g,
                                    onShowResult: _showResultFromGameOver,
                                    onRestart: _restartMatch,
                                    onExit: _exitToMenu,
                                  ),
                              GameConstants.resultOverlayId: (context, g) =>
                                  ResultOverlay(
                                    game: g,
                                    onRestart: _restartMatch,
                                    onExit: _exitToMenu,
                                  ),
                            },
                          ),
                        ),

                        ColoredBox(
                          color: menuNight,
                          child: SizedBox(
                            height: hintHeight,
                            child: Row(
                              children: [
                                Expanded(
                                  child: ValueListenableBuilder(
                                    valueListenable: game.hint,
                                    builder: (context, value, _) => FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        value,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: menuInk,
                                          fontSize: short || narrow ? 12 : 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (ref.watch(
                                  settingsProvider.select((s) => s.showFps),
                                ))
                                  ValueListenableBuilder(
                                    valueListenable: game.fps,
                                    builder: (context, n, _) => Text(
                                      n > 0 ? '$n FPS' : '',
                                      style: const TextStyle(
                                        color: menuMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
