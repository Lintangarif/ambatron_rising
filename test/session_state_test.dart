import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/state/game_status_provider.dart';
import 'package:ambatron_rising/state/score_provider.dart';
import 'package:ambatron_rising/state/settings_provider.dart';
import 'package:ambatron_rising/state/wave_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Wave provider tracks current, remaining and completed waves', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(waveProvider.notifier);
    notifier.setWave(2, 3);
    notifier.decrementEnemy();
    expect(container.read(waveProvider).currentWave, 2);
    expect(container.read(waveProvider).remainingEnemies, 2);
    notifier.completeWave();
    notifier.completeWave();
    notifier.completeWave();
    notifier.completeWave();
    expect(container.read(waveProvider).completedWaves, 3);
    notifier.reset();
    expect(container.read(waveProvider).currentWave, 1);
    expect(container.read(waveProvider).completedWaves, 0);
  });

  test('Score and status providers reset cleanly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final score = container.read(scoreProvider.notifier);
    score.addEnemyDefeated();
    score.addEnemyDefeated(points: 50);
    expect(container.read(scoreProvider).score, 150);
    expect(container.read(scoreProvider).enemiesDefeated, 2);
    score.reset();
    expect(container.read(scoreProvider).score, 0);

    final status = container.read(gameStatusProvider.notifier);
    status.setStatus(GameStatus.paused);
    expect(container.read(gameStatusProvider), GameStatus.paused);
    status.reset();
    expect(container.read(gameStatusProvider), GameStatus.menu);
  });

  test('Settings persist SFX, clamped volume, and FPS visibility', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(settingsProvider.notifier);
    notifier.toggleSfx(false);
    notifier.setSfxVolume(1.8);
    notifier.toggleBgm(false);
    notifier.setBgmVolume(2.0);
    notifier.toggleShowFps(false);
    final state = container.read(settingsProvider);
    expect(state.sfxEnabled, isFalse);
    expect(state.sfxVolume, 1.0);
    expect(state.bgmEnabled, isFalse);
    expect(state.bgmVolume, 1.0);
    expect(state.showFps, isFalse);
    notifier.setSfxVolume(-1);
    notifier.setBgmVolume(-1);
    expect(container.read(settingsProvider).sfxVolume, 0.0);
    expect(container.read(settingsProvider).bgmVolume, 0.0);
  });
}
