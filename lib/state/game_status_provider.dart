import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/enums.dart';

class GameStatusNotifier extends Notifier<GameStatus> {
  @override
  GameStatus build() => GameStatus.menu;

  void setStatus(GameStatus status) {
    state = status;
  }

  void reset() {
    state = GameStatus.menu;
  }
}

final gameStatusProvider = NotifierProvider<GameStatusNotifier, GameStatus>(
  GameStatusNotifier.new,
);
