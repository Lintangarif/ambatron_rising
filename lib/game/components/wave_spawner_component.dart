import 'package:flame/components.dart';

import '../../core/enums.dart';
import 'amba_walk_component.dart';

class WaveSpawn {
  const WaveSpawn(this.row, this.type);

  final int row;
  final EnemyType type;
}

/// Deterministic three-wave schedule. Rows are numbered 0..4 from the top.
class WaveSpawnerComponent extends Component {
  WaveSpawnerComponent({
    required this.onWaveStarted,
    required this.onSpawnEnemy,
    required this.liveEnemyCount,
    required this.onWaveCleared,
    required this.isPlaying,
  });

  static const double prepTime = 8;
  static const double spawnGap = 5;
  static const double waveGap = 5;

  static const List<List<WaveSpawn>> schedule = [
    [
      WaveSpawn(2, EnemyType.ambaDroidV1),
      WaveSpawn(2, EnemyType.ambaDroidV1),
      WaveSpawn(1, EnemyType.ambaDroidV1),
    ],
    [
      WaveSpawn(1, EnemyType.pakVinsen),
      WaveSpawn(2, EnemyType.pakVinsen),
      WaveSpawn(3, EnemyType.pakVinsen),
    ],
    [
      WaveSpawn(0, EnemyType.ambaDroidV1),
      WaveSpawn(2, EnemyType.pakVinsen),
      WaveSpawn(4, EnemyType.ambaDroidV1),
      WaveSpawn(1, EnemyType.pakVinsen),
      WaveSpawn(3, EnemyType.ambaDroidV1),
    ],
  ];

  final void Function(int wave, int remainingEnemies) onWaveStarted;
  final void Function(EnemyType type, int row, AmbaArmor armor) onSpawnEnemy;
  final int Function() liveEnemyCount;
  final void Function(int wave) onWaveCleared;
  final bool Function() isPlaying;

  bool _started = false;
  int _waveIndex = 0;
  double _waveElapsed = 0;
  int _nextSpawnIndex = 0;
  bool _cleared = false;
  bool _waitingGap = false;
  double _gapRemaining = 0;
  int _ambaArmorIndex = 0;

  int get currentWave => _waveIndex + 1;
  bool get isWaitingGap => _waitingGap;

  void restart() {
    _started = false;
    _waveIndex = 0;
    _waveElapsed = 0;
    _nextSpawnIndex = 0;
    _cleared = false;
    _waitingGap = false;
    _gapRemaining = 0;
    _ambaArmorIndex = 0;
  }

  void _startWave(int index) {
    _waveIndex = index;
    _waveElapsed = 0;
    _nextSpawnIndex = 0;
    _cleared = false;
    onWaveStarted(index + 1, schedule[index].length);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dt < 0 || !isPlaying()) return;
    if (!_started) {
      _started = true;
      _startWave(0);
    }

    if (_waitingGap) {
      _gapRemaining -= dt;
      if (_gapRemaining <= 0) {
        _waitingGap = false;
        _startWave(_waveIndex + 1);
      }
      return;
    }

    _waveElapsed += dt;
    final entries = schedule[_waveIndex];
    final firstDelay = _waveIndex == 0 ? prepTime : 0.0;
    while (_nextSpawnIndex < entries.length &&
        _waveElapsed >= firstDelay + _nextSpawnIndex * spawnGap) {
      final entry = entries[_nextSpawnIndex++];
      final armor = entry.type == EnemyType.ambaDroidV1
          ? AmbaArmor.values[_ambaArmorIndex++ % AmbaArmor.values.length]
          : AmbaArmor.standard;
      onSpawnEnemy(entry.type, entry.row, armor);
    }

    if (!_cleared &&
        _nextSpawnIndex >= entries.length &&
        liveEnemyCount() == 0) {
      _cleared = true;
      onWaveCleared(_waveIndex + 1);
      if (_waveIndex < schedule.length - 1) {
        _waitingGap = true;
        _gapRemaining = waveGap;
      }
    }
  }
}
