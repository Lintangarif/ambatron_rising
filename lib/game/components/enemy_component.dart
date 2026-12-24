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
  AmbaDroidComponent() : super(maxHp: 100, speed: 35, damage: 15);
}

class PakVinsenComponent extends EnemyComponent {
  PakVinsenComponent() : super(maxHp: 60, speed: 75, damage: 12);
}
