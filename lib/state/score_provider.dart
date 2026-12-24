import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScoreState {
  const ScoreState({
    this.score = 0,
    this.enemiesDefeated = 0,
  });

  final int score;
  final int enemiesDefeated;

  ScoreState copyWith({int? score, int? enemiesDefeated}) {
    return ScoreState(
      score: score ?? this.score,
      enemiesDefeated: enemiesDefeated ?? this.enemiesDefeated,
    );
  }
}

class ScoreNotifier extends Notifier<ScoreState> {
  @override
  ScoreState build() => const ScoreState();

  void addEnemyDefeated({int points = 100}) {
    state = state.copyWith(
      score: state.score + points,
      enemiesDefeated: state.enemiesDefeated + 1,
    );
  }

  void reset() {
    state = const ScoreState();
  }
}

final scoreProvider = NotifierProvider<ScoreNotifier, ScoreState>(
  ScoreNotifier.new,
);
