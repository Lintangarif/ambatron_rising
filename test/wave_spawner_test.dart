import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/game/components/amba_walk_component.dart';
import 'package:ambatron_rising/game/components/wave_spawner_component.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Three-wave schedule respects gaps, clears, and final wave', () {
    var live = 0;
    var playing = true;
    final starts = <(int, int)>[];
    final spawns = <(EnemyType, int, AmbaArmor)>[];
    final cleared = <int>[];
    final spawner = WaveSpawnerComponent(
      onWaveStarted: (wave, remaining) => starts.add((wave, remaining)),
      onSpawnEnemy: (type, row, armor) {
        spawns.add((type, row, armor));
        live++;
      },
      liveEnemyCount: () => live,
      onWaveCleared: cleared.add,
      isPlaying: () => playing,
    );

    spawner.update(0);
    expect(starts, [(1, 3)]);
    expect(spawner.currentWave, 1);

    spawner.update(7.9);
    expect(spawns, isEmpty);

    spawner.update(0.2);
    expect(spawns, [(EnemyType.ambaDroidV1, 2, AmbaArmor.standard)]);

    // Queue still has unspawned enemies: going idle now must not clear/advance.
    final savedLive = live;
    live = 0;
    spawner.update(0.1);
    expect(cleared, isEmpty);
    expect(starts, [(1, 3)]);
    live = savedLive;

    spawner.update(4.9);
    expect(spawns, hasLength(2));
    expect(spawns.last, (EnemyType.ambaDroidV1, 2, AmbaArmor.redHelmet));

    spawner.update(5);
    expect(spawns, hasLength(3));
    expect(spawns.last, (EnemyType.ambaDroidV1, 1, AmbaArmor.greenHeavy));

    live = 0;
    spawner.update(0.1);
    expect(cleared, [1]);
    expect(starts, [(1, 3)]);
    expect(spawner.isWaitingGap, isTrue);
    expect(spawner.currentWave, 1);

    // No next wave during the five second inter-wave gap.
    spawner.update(2.4);
    spawner.update(2.4);
    expect(starts, [(1, 3)]);
    spawner.update(0.3);
    expect(starts, [(1, 3), (2, 3)]);
    expect(spawner.currentWave, 2);

    // Paused simulation advances nothing.
    playing = false;
    spawner.update(100);
    expect(spawns, hasLength(3));
    playing = true;

    // Wave 2: three Pak Vinsen runners, first spawns immediately on next tick.
    spawner.update(0.1);
    expect(spawns, hasLength(4));
    expect(spawns.last.$1, EnemyType.pakVinsen);
    expect(spawns.last.$2, 1);
    spawner.update(5);
    spawner.update(5);
    expect(spawns, hasLength(6));
    live = 0;
    spawner.update(0.1);
    expect(cleared, [1, 2]);
    spawner.update(5.1);
    expect(starts.last, (3, 5));

    // Wave 3: mixed five enemies.
    spawner.update(0.1);
    spawner.update(5);
    spawner.update(5);
    spawner.update(5);
    spawner.update(5);
    expect(spawns, hasLength(11));
    expect(spawns.sublist(6).map((s) => s.$2), [0, 2, 4, 1, 3]);
    expect(spawns.sublist(6).map((s) => s.$1), [
      EnemyType.ambaDroidV1,
      EnemyType.pakVinsen,
      EnemyType.ambaDroidV1,
      EnemyType.pakVinsen,
      EnemyType.ambaDroidV1,
    ]);

    live = 0;
    spawner.update(0.1);
    expect(cleared, [1, 2, 3]);
    spawner.update(30);
    expect(spawns, hasLength(11));
    expect(starts, hasLength(3));
  });
}
