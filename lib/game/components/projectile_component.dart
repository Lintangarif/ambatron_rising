import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'enemy_component.dart';
import 'arena_grid_component.dart';

class ProjectileComponent extends PositionComponent with CollisionCallbacks {
  ProjectileComponent({this.speed = 260, this.damage = 25})
    : super(size: Vector2(16, 5), anchor: Anchor.center, priority: 2);
  final double speed, damage;
  bool spent = false;
  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x += speed * dt;
    if (position.x >
        ArenaGridComponent.widthPx + ArenaGridComponent.entryWidth) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), Paint()..color = const Color(0xff78eddf));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is EnemyComponent && !spent && other.hp > 0) {
      spent = true;
      other.hp = (other.hp - damage).clamp(0, other.maxHp);
      removeFromParent();
    }
  }
}
