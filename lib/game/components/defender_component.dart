import 'package:flame/components.dart';

abstract class DefenderComponent extends PositionComponent {
  DefenderComponent({required this.maxHp}) : hp = maxHp;

  final double maxHp;
  double hp;
}

class SiImutComponent extends DefenderComponent {
  SiImutComponent() : super(maxHp: 100);
}

class MasFuadComponent extends DefenderComponent {
  MasFuadComponent() : super(maxHp: 300);
}

class MasFaizComponent extends DefenderComponent {
  MasFaizComponent() : super(maxHp: 120);
}
