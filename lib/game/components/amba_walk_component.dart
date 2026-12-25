import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/flame.dart';

enum AmbaArmor {
  standard('amba-standard-approved-face.png'),
  redHelmet('amba-red-helmet-approved-face.png'),
  greenHeavy('amba-green-heavy-approved-face.png');

  const AmbaArmor(this.spriteSheet);

  final String spriteSheet;
}

/// Left-facing visual for Amba. Its parent controls movement and collisions.
class AmbaWalkComponent extends SpriteAnimationComponent {
  AmbaWalkComponent({
    super.position,
    Vector2? size,
    this.armor = AmbaArmor.standard,
  }) : super(
         anchor: Anchor.bottomCenter,
         size: size ?? Vector2.all(64),
         paint: Paint()
           ..filterQuality = FilterQuality.none
           ..isAntiAlias = false,
       );

  final AmbaArmor armor;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final sheet = await Flame.images.load(
      'characters/amba/${armor.spriteSheet}',
    );
    animation = SpriteAnimation.fromFrameData(
      sheet,
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.15,
        textureSize: Vector2.all(192),
      ),
    );
  }
}
