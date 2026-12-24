import 'package:flame/game.dart';

class AmbatronGame extends FlameGame with HasCollisionDetection {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
  }

  void resetArena() {}
}
