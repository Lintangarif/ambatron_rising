import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class ProjectileComponent extends PositionComponent with CollisionCallbacks {
  ProjectileComponent({
    this.speed = 260,
    this.damage = 25,
  });

  final double speed;
  final double damage;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }
}
