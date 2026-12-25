import '../../core/unit_profile.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

abstract class EnemyComponent extends PositionComponent
    with CollisionCallbacks {
  EnemyComponent({
    required this.maxHp,
    required this.speed,
    required this.damage,
  }) : hp = maxHp;

  final double maxHp;
  final double speed;
  final double damage;
  double hp;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }
}

class AmbaDroidComponent extends EnemyComponent {
  AmbaDroidComponent()
    : super(
        maxHp: UnitProfile.amba.hp,
        speed: UnitProfile.amba.speed,
        damage: UnitProfile.amba.damage,
      );
}

class PakVinsenComponent extends EnemyComponent {
  PakVinsenComponent()
    : super(
        maxHp: UnitProfile.pakVinsen.hp,
        speed: UnitProfile.pakVinsen.speed,
        damage: UnitProfile.pakVinsen.damage,
      );
}
