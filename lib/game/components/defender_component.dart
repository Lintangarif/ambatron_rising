import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/flame.dart';

import '../../characters/roster.dart';
import '../../core/constants.dart';
import '../../core/unit_profile.dart';

abstract class DefenderComponent extends PositionComponent {
  DefenderComponent(this.profile)
    : hp = profile.hp,
      super(size: Vector2.all(76), anchor: Anchor.center, priority: 1);
  final UnitProfile profile;
  double get maxHp => profile.hp;
  double hp;
  bool _dead = false;
  void Function(DefenderComponent defender)? onDefeated;

  bool get isAlive => !_dead && hp > 0;
  bool get isDead => !isAlive;

  void takeDamage(double amount) {
    if (!isAlive || amount <= 0) return;
    hp = (hp - amount).clamp(0, maxHp);
    if (hp <= 0 && !_dead) {
      _dead = true;
      onDefeated?.call(this);
    }
  }

  /// Marks the defender as gone without triggering the death callback.
  ///
  /// Used when the player removes a unit manually from the arena.
  void retire() {
    _dead = true;
  }

  final _shadowPaint = Paint()..color = const Color(0x9409121c);
  @override
  void render(Canvas canvas) {
    canvas.drawOval(const Rect.fromLTWH(14, 65, 48, 9), _shadowPaint);
  }

  @override
  Future<void> onLoad() async {
    final entry = roster.firstWhere((e) => e.profile == profile);
    final sheet = await Flame.images.load('characters/${entry.path}');
    add(
      SpriteAnimationComponent(
        size: size.clone(),
        paint: Paint()..filterQuality = FilterQuality.none,
        animation: SpriteAnimation.fromFrameData(
          sheet,
          SpriteAnimationData.sequenced(
            amount: 4,
            stepTime: .18,
            textureSize: Vector2.all(sheet.height.toDouble()),
          ),
        ),
      ),
    );
    add(RectangleHitbox());
  }
}

class SiImutComponent extends DefenderComponent {
  SiImutComponent({void Function()? produce}) : super(UnitProfile.siImut) {
    if (produce != null) {
      add(
        TimerComponent(
          period: GameConstants.siImutPeriod.toDouble(),
          repeat: true,
          onTick: () {
            if (isAlive) produce();
          },
        ),
      );
    }
  }
}

class MasFuadComponent extends DefenderComponent {
  MasFuadComponent() : super(UnitProfile.masFuad);
}

class MasFaizComponent extends DefenderComponent {
  MasFaizComponent({void Function()? shoot}) : super(UnitProfile.masFaiz) {
    if (shoot != null) {
      add(
        TimerComponent(
          period: 1.4,
          repeat: true,
          onTick: () {
            if (isAlive) shoot();
          },
        ),
      );
    }
  }
}
