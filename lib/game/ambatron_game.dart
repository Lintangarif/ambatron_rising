import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import 'components/arena_grid_component.dart';
import 'components/defender_component.dart';
import 'components/projectile_component.dart';

class AmbatronGame extends FlameGame with HasCollisionDetection {
  AmbatronGame({
    required this.selection,
    required this.spend,
    required this.earn,
  }) : super(
         camera: CameraComponent.withFixedResolution(
           width: ArenaGridComponent.sceneWidth,
           height: ArenaGridComponent.sceneHeight,
         ),
       );
  final UnitType? Function() selection;
  final bool Function(int) spend;
  final void Function(int) earn;
  final cells = <(int, int), DefenderComponent>{};
  final hint = ValueNotifier('Pilih kartu pembela, lalu ketuk petak kosong.');
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2(
      -ArenaGridComponent.baseWidth,
      -ArenaGridComponent.skylineHeight,
    );
    world.add(ArenaGridComponent(place));
    world.add(TimerComponent(period: 5, repeat: true, onTick: () => earn(10)));
  }

  void place(int row, int col) {
    if (row < 0 ||
        row >= GameConstants.gridRows ||
        col < 0 ||
        col >= GameConstants.gridCols) {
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
      UnitType.siImut => SiImutComponent(produce: () => earn(25)),
      UnitType.masFuad => MasFuadComponent(),
      UnitType.masFaiz => MasFaizComponent(
        shoot: () => world.add(
          ProjectileComponent()..position = center + Vector2(28, -3),
        ),
      ),
    };
    cells[(row, col)] = defender;
    world.add(defender..position = center);
    hint.value = '${unit.label} ditempatkan di jalur ${row + 1}.';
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

  void resetArena() {}
}
