import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';

import '../../core/unit_profile.dart';
import 'amba_walk_component.dart';
import 'defender_component.dart';

/// Called once when an enemy dies, escapes past the left edge, or is removed.
typedef EnemyCallback = void Function(EnemyComponent enemy);

abstract class EnemyComponent extends PositionComponent
    with CollisionCallbacks {
  EnemyComponent({
    required this.maxHp,
    required this.speed,
    required this.damage,
    Vector2? size,
    this.attackInterval = 1.0,
  }) : hp = maxHp,
       super(size: size ?? Vector2.all(64), anchor: Anchor.center, priority: 1);

  final double maxHp;
  final double speed;
  final double damage;
  final double attackInterval;
  double hp;

  EnemyCallback? onDefeated;
  EnemyCallback? onBreached;
  bool Function()? isPlaying;

  bool _dead = false;
  bool _breached = false;
  DefenderComponent? _blockingDefender;
  double _attackTimer = 0;

  bool get isDead => _dead || hp <= 0;
  bool get isBreached => _breached;
  DefenderComponent? get blockingDefender => _blockingDefender;
  double get hitboxLeft => position.x - size.x / 2;

  bool get _playing => isPlaying?.call() ?? true;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
    await addVisual();
  }

  Future<void> addVisual();

  void takeDamage(double amount) {
    if (isDead || amount <= 0) return;
    hp = (hp - amount).clamp(0, maxHp);
    if (hp <= 0 && !_dead) {
      _dead = true;
      onDefeated?.call(this);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dt <= 0 || isDead || _breached || !_playing) return;

    final blocker = _blockingDefender;
    if (blocker != null && blocker.isAlive) {
      _attackTimer += dt;
      while (_attackTimer >= attackInterval && blocker.isAlive) {
        _attackTimer -= attackInterval;
        blocker.takeDamage(damage);
      }
      if (!blocker.isAlive) {
        _blockingDefender = null;
        _attackTimer = 0;
      }
      return;
    }

    _blockingDefender = null;
    _attackTimer = 0;
    position.x -= speed * dt;
    if (hitboxLeft <= 0) {
      _breached = true;
      onBreached?.call(this);
    }
  }

  bool _sameLane(DefenderComponent other) =>
      (other.position.y - position.y).abs() < size.y * 0.5;

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (isDead ||
        other is! DefenderComponent ||
        !other.isAlive ||
        !_sameLane(other)) {
      return;
    }
    final current = _blockingDefender;
    if (current == null || !current.isAlive) {
      _blockingDefender = other;
      _attackTimer = 0;
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other == _blockingDefender) {
      _blockingDefender = null;
      _attackTimer = 0;
    }
  }
}

class AmbaDroidComponent extends EnemyComponent {
  AmbaDroidComponent({this.armor = AmbaArmor.standard})
    : super(
        maxHp: UnitProfile.amba.hp,
        speed: UnitProfile.amba.speed,
        damage: UnitProfile.amba.damage,
      );

  final AmbaArmor armor;

  @override
  Future<void> addVisual() async {
    add(
      AmbaWalkComponent(
        armor: armor,
        position: Vector2(size.x / 2, size.y),
        size: Vector2.all(64),
      ),
    );
  }
}

class PakVinsenComponent extends EnemyComponent {
  PakVinsenComponent()
    : super(
        maxHp: UnitProfile.pakVinsen.hp,
        speed: UnitProfile.pakVinsen.speed,
        damage: UnitProfile.pakVinsen.damage,
      );

  @override
  Future<void> addVisual() async {
    add(
      _PakVinsenRunComponent(
        position: Vector2(size.x / 2, size.y),
        size: Vector2.all(64),
      ),
    );
  }
}

/// Left-facing 4-frame run cycle for Pak Vinsen.
class _PakVinsenRunComponent extends SpriteAnimationComponent {
  _PakVinsenRunComponent({super.position, super.size})
    : super(
        anchor: Anchor.bottomCenter,
        paint: Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final sheet = await Flame.images.load('characters/pak_vinsen/run.png');
    final frameWidth = sheet.width / 4;
    animation = SpriteAnimation.fromFrameData(
      sheet,
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.11,
        textureSize: Vector2(frameWidth.toDouble(), sheet.height.toDouble()),
      ),
    );
  }
}
