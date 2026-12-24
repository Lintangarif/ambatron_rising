import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';

class WaveState {
  const WaveState({
    this.currentWave = 1,
    this.totalWaves = GameConstants.totalWaves,
    this.remainingEnemies = 0,
  });

  final int currentWave;
  final int totalWaves;
  final int remainingEnemies;

  WaveState copyWith({
    int? currentWave,
    int? totalWaves,
    int? remainingEnemies,
  }) {
    return WaveState(
      currentWave: currentWave ?? this.currentWave,
      totalWaves: totalWaves ?? this.totalWaves,
      remainingEnemies: remainingEnemies ?? this.remainingEnemies,
    );
  }
}

class WaveNotifier extends Notifier<WaveState> {
  @override
  WaveState build() => const WaveState();

  void setWave(int wave, int remainingEnemies) {
    state = state.copyWith(
      currentWave: wave,
      remainingEnemies: remainingEnemies,
    );
  }

  void decrementEnemy() {
    if (state.remainingEnemies > 0) {
      state = state.copyWith(remainingEnemies: state.remainingEnemies - 1);
    }
  }

  void reset() {
    state = const WaveState();
  }
}

final waveProvider = NotifierProvider<WaveNotifier, WaveState>(
  WaveNotifier.new,
);
