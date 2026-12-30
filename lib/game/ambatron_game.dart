import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import 'components/amba_walk_component.dart';
import 'components/arena_grid_component.dart';
import 'components/defender_component.dart';
import 'components/enemy_component.dart';
import 'components/projectile_component.dart';
import 'components/wave_spawner_component.dart';

class AmbatronGame extends FlameGame with HasCollisionDetection {
  AmbatronGame({
    required this.selection,
    required this.spend,
    required this.earn,
    this.status,
    this.onEnemyDefeated,
    this.onWaveStarted,
    this.onWaveCleared,
    this.onPlayerWon,
    this.onPlayerLost,
    this.onDefenderPlaced,
    this.removalMode,
    this.onDefenderRemoved,
  }) : super(
         camera: CameraComponent.withFixedResolution(
           width: ArenaGridComponent.sceneWidth,
           height: ArenaGridComponent.sceneHeight,
         ),
       );
  final UnitType? Function() selection;
  final bool Function(int) spend;
  final void Function(int) earn;
  final GameStatus Function()? status;
  final void Function(EnemyComponent enemy)? onEnemyDefeated;
  final void Function(int wave, int remainingEnemies)? onWaveStarted;
  final void Function(int wave)? onWaveCleared;
  final void Function()? onPlayerWon;
  final void Function()? onPlayerLost;
  final void Function()? onDefenderPlaced;
  final bool Function()? removalMode;
  final void Function()? onDefenderRemoved;

  final cells = <(int, int), DefenderComponent>{};
  final enemies = <EnemyComponent>{};
  final hint = ValueNotifier('Pilih kartu pembela, lalu ketuk petak kosong.');
  WaveSpawnerComponent? spawner;
  bool _finished = false;

  bool get isPlaying =>
      (status?.call() ?? GameStatus.playing) == GameStatus.playing;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2(
      -ArenaGridComponent.baseWidth,
      -ArenaGridComponent.skylineHeight,
    );
    world.add(ArenaGridComponent(place));
    world.add(
      TimerComponent(
        period: 5,
        repeat: true,
        onTick: () {
          if (isPlaying) earn(10);
        },
      ),
    );
    spawner = WaveSpawnerComponent(
      onWaveStarted: (wave, remaining) => onWaveStarted?.call(wave, remaining),
      onSpawnEnemy: _spawnEnemy,
      liveEnemyCount: () => enemies.length,
      onWaveCleared: _handleWaveCleared,
      isPlaying: () => isPlaying,
    );
    world.add(spawner!);
  }

  void _spawnEnemy(EnemyType type, int row, AmbaArmor armor) {
    final EnemyComponent enemy = switch (type) {
      EnemyType.ambaDroidV1 => AmbaDroidComponent(armor: armor),
      EnemyType.pakVinsen => PakVinsenComponent(),
    };
    enemy
      ..onDefeated = _handleEnemyDefeated
      ..onBreached = _handleEnemyBreached
      ..isPlaying = (() => isPlaying)
      ..position = Vector2(
        ArenaGridComponent.widthPx + ArenaGridComponent.entryWidth / 2,
        ArenaGridComponent.cellCenter(row, 0).y,
      );
    enemies.add(enemy);
    world.add(enemy);
  }

  void _handleEnemyDefeated(EnemyComponent enemy) {
    if (!enemies.remove(enemy)) return;
    onEnemyDefeated?.call(enemy);
    enemy.removeFromParent();
  }

  void _handleEnemyBreached(EnemyComponent enemy) {
    if (_finished || !isPlaying) return;
    _finished = true;
    enemies.remove(enemy);
    enemy.removeFromParent();
    onPlayerLost?.call();
  }

  void _handleWaveCleared(int wave) {
    onWaveCleared?.call(wave);
    if (wave >= GameConstants.totalWaves && !_finished) {
      _finished = true;
      onPlayerWon?.call();
    }
  }

  void _handleDefenderDefeated(DefenderComponent defender) {
    final entry = cells.entries
        .where((e) => e.value == defender)
        .map((e) => e.key)
        .toList();
    for (final key in entry) {
      if (cells[key] == defender) cells.remove(key);
    }
    defender.removeFromParent();
  }

  void place(int row, int col) {
    if (row < 0 ||
        row >= GameConstants.gridRows ||
        col < 0 ||
        col >= GameConstants.gridCols) {
      return;
    }
    if (!isPlaying) {
      hint.value = 'Pertandingan sedang dijeda.';
      return;
    }
    if (removalMode?.call() ?? false) {
      removeUnit(row, col);
      return;
    }
    final unit = selection();
    if (unit == null) {
      hint.value = 'Pilih salah satu kartu pembela.';
      return;
    }
    if (cells.containsKey((row, col))) {
      hint.value = 'Petak sudah terisi. Gunakan petak lain.';
      return;
    }
    if (!spend(unit.cost)) {
      hint.value = 'Energi belum cukup untuk ${unit.label}.';
      return;
    }
    final center = ArenaGridComponent.cellCenter(row, col);
    final defender = switch (unit) {
      UnitType.siImut => SiImutComponent(
        produce: () {
          if (isPlaying) earn(GameConstants.siImutEnergy);
        },
      ),
      UnitType.masFuad => MasFuadComponent(),
      UnitType.masFaiz => MasFaizComponent(
        shoot: () {
          if (!isPlaying) return;
          world.add(ProjectileComponent()..position = center + Vector2(28, -3));
        },
      ),
    };
    defender.onDefeated = _handleDefenderDefeated;
    cells[(row, col)] = defender;
    world.add(defender..position = center);
    hint.value = '${unit.label} ditempatkan di jalur ${row + 1}.';
    onDefenderPlaced?.call();
  }

  /// Removes the defender on [row], [col] and refunds its energy cost.
  ///
  /// Returns true when a unit was actually removed. Empty cells leave the
  /// removal mode active so the player can pick another occupied cell.
  bool removeUnit(int row, int col) {
    if (row < 0 ||
        row >= GameConstants.gridRows ||
        col < 0 ||
        col >= GameConstants.gridCols) {
      return false;
    }
    if (!isPlaying) {
      hint.value = 'Pertandingan sedang dijeda.';
      return false;
    }
    final defender = cells[(row, col)];
    if (defender == null) {
      hint.value = 'Tidak ada unit di petak ini.';
      return false;
    }
    cells.remove((row, col));
    defender.retire();
    defender.removeFromParent();
    final unit = defender.profile.unit;
    final refund = unit?.cost ?? 0;
    if (refund > 0) earn(refund);
    hint.value = unit == null
        ? 'Unit dihapus.'
        : '${unit.label} dihapus. Energi +$refund.';
    onDefenderRemoved?.call();
    return true;
  }

  final fps = ValueNotifier<int>(0);
  double _elapsed = 0;
  int _frames = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (dt <= 0) return;
    _elapsed += dt;
    _frames++;
    if (_elapsed >= 2) {
      fps.value = (_frames / _elapsed).round();
      _frames = 0;
      _elapsed = 0;
    }
  }

  /// Clears dynamic arena entities and restarts the single spawner.
  ///
  /// The active app restart path replaces the `/game` route so the whole
  /// Riverpod session scope is recreated. This method is kept for in-place
  /// arena resets and never creates an extra energy timer or spawner.
  void resetArena() {
    for (final enemy in enemies.toList()) {
      enemy.removeFromParent();
    }
    enemies.clear();
    for (final defender in cells.values.toList()) {
      defender.removeFromParent();
    }
    cells.clear();
    final projectiles = world.children
        .whereType<ProjectileComponent>()
        .toList();
    for (final projectile in projectiles) {
      projectile.removeFromParent();
    }
    _finished = false;
    _elapsed = 0;
    _frames = 0;
    fps.value = 0;
    spawner?.restart();
    hint.value = 'Pilih kartu pembela, lalu ketuk petak kosong.';
  }
}
