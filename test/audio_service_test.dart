import 'package:ambatron_rising/game/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AudioService preloads once and plays enabled sounds', () async {
    final played = <(String, double)>[];
    var preloadCalls = 0;
    List<String>? preloaded;
    final audio = AudioService(
      player: (file, volume) async {
        played.add((file, volume));
      },
      preloader: (files) async {
        preloadCalls++;
        preloaded = files;
      },
    );

    await audio.preload();
    await audio.preload();
    expect(preloadCalls, 1);
    expect(preloaded, AudioService.allFiles);

    audio.playPlaceUnit();
    audio.playEnemyDefeated(volume: 0.4);
    audio.playWaveStart(volume: 0.6);
    audio.playVictory(volume: 0.7);
    audio.playDefeat(volume: 0.5);
    expect(played, [
      (AudioService.placeUnitFile, 1.0),
      (AudioService.enemyDefeatedFile, 0.4),
      (AudioService.waveStartFile, 0.6),
      (AudioService.victoryFile, 0.7),
      (AudioService.defeatFile, 0.5),
    ]);

    audio.playPlaceUnit(enabled: false);
    audio.playEnemyDefeated(volume: 0);
    expect(played, hasLength(5));
  });

  test('AudioService swallows preload and playback failures', () async {
    final audio = AudioService(
      player: (file, volume) => Future<void>.error(StateError('no device')),
      preloader: (files) => Future<void>.error(StateError('offline')),
    );
    await audio.preload();
    audio.playPlaceUnit();
    audio.playEnemyDefeated();
    await Future<void>.delayed(Duration.zero);
    // Reaches here without throwing.
    expect(true, isTrue);
  });

  test(
    'AudioService switches BGM tracks, volume, toggle, and gesture gate',
    () {
      final events = <String>[];
      final audio = AudioService(
        requireUserGesture: true,
        bgmPlay: (file, volume) async {
          events.add('play:$file:$volume');
        },
        bgmStop: () async {
          events.add('stop');
        },
        bgmVolume: (volume) async {
          events.add('volume:$volume');
        },
      );

      audio.playBgm(AudioTrack.menu, volume: 0.4);
      expect(events, isEmpty, reason: 'web waits for first user gesture');
      audio.unlock();
      expect(events, ['play:${AudioService.menuBgmFile}:0.4']);

      audio.playBgm(AudioTrack.menu, volume: 0.7);
      expect(events.last, 'volume:0.7');
      expect(events.where((e) => e.startsWith('play:')), hasLength(1));

      audio.playBgm(AudioTrack.battleWave1, volume: 0.5);
      expect(events.last, 'play:${AudioService.battleWave1File}:0.5');

      expect(AudioService.battleForWave(1), AudioTrack.battleWave1);
      expect(AudioService.battleForWave(2), AudioTrack.battleWave2);
      expect(AudioService.battleForWave(3), AudioTrack.battleWave3);
      audio.playBgm(AudioService.battleForWave(2), volume: 0.5);
      expect(events.last, 'play:${AudioService.battleWave2File}:0.5');
      audio.playBgm(AudioService.battleForWave(3), volume: 0.5);
      expect(events.last, 'play:${AudioService.battleWave3File}:0.5');

      audio.playBgm(AudioTrack.victory, volume: 0.6);
      expect(events.last, 'play:${AudioService.victoryBgmFile}:0.6');
      audio.playBgm(AudioTrack.defeat, volume: 0.5);
      expect(events.last, 'play:${AudioService.defeatBgmFile}:0.5');

      audio.syncBgm(enabled: false, volume: 0.5);
      expect(events.last, 'stop');
      audio.syncBgm(enabled: true, volume: 0.3);
      expect(events.last, 'play:${AudioService.defeatBgmFile}:0.3');

      audio.syncBgm(enabled: true, volume: 0);
      expect(events.last, 'stop');
    },
  );
}
