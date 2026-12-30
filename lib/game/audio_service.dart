import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

typedef SfxPlayer = Future<void> Function(String file, double volume);
typedef SfxPreloader = Future<void> Function(List<String> files);
typedef BgmPlay = Future<void> Function(String file, double volume);
typedef BgmStop = Future<void> Function();
typedef BgmVolume = Future<void> Function(double volume);

enum AudioTrack { menu, battleWave1, battleWave2, battleWave3, victory, defeat }

/// Plays the bundled original SFX and looping BGM in `assets/audio/`.
///
/// Failures (missing audio device, blocked autoplay, platform issues) are
/// swallowed so sound never breaks the game flow. Tests can inject fakes.
class AudioService {
  AudioService({
    SfxPlayer? player,
    SfxPreloader? preloader,
    BgmPlay? bgmPlay,
    BgmStop? bgmStop,
    BgmVolume? bgmVolume,
    bool requireUserGesture = kIsWeb,
  }) : _player = player ?? _flamePlayer,
       _preloader = preloader ?? _flamePreloader,
       _bgmPlay = bgmPlay ?? _flameBgmPlay,
       _bgmStop = bgmStop ?? _flameBgmStop,
       _bgmVolume = bgmVolume ?? _flameBgmVolume,
       _unlocked = !requireUserGesture;

  static const placeUnitFile = 'place_unit.wav';
  static const enemyDefeatedFile = 'enemy_defeated.wav';
  static const waveStartFile = 'wave_start.wav';
  static const victoryFile = 'victory.wav';
  static const defeatFile = 'defeat.wav';
  static const menuBgmFile = 'bgm_menu.wav';
  static const battleWave1File = 'bgm_battle_wave1.wav';
  static const battleWave2File = 'bgm_battle_wave2.wav';
  static const battleWave3File = 'bgm_battle_wave3.wav';
  static const victoryBgmFile = 'bgm_victory.wav';
  static const defeatBgmFile = 'bgm_defeat.wav';
  static const sfxFiles = [
    placeUnitFile,
    enemyDefeatedFile,
    waveStartFile,
    victoryFile,
    defeatFile,
  ];
  static const bgmFiles = [
    menuBgmFile,
    battleWave1File,
    battleWave2File,
    battleWave3File,
    victoryBgmFile,
    defeatBgmFile,
  ];
  static const allFiles = [...sfxFiles, ...bgmFiles];

  static AudioTrack battleForWave(int wave) => switch (wave) {
    <= 1 => AudioTrack.battleWave1,
    2 => AudioTrack.battleWave2,
    _ => AudioTrack.battleWave3,
  };

  final SfxPlayer _player;
  final SfxPreloader _preloader;
  final BgmPlay _bgmPlay;
  final BgmStop _bgmStop;
  final BgmVolume _bgmVolume;
  bool _preloaded = false;
  bool _unlocked;
  AudioTrack? _desiredTrack;
  String? _activeFile;
  bool _bgmEnabled = true;
  double _bgmLevel = 0.45;

  Future<void> preload() async {
    if (_preloaded) return;
    _preloaded = true;
    try {
      await _preloader(allFiles);
    } catch (_) {
      _preloaded = false;
    }
  }

  /// Web browsers block audio until the first user gesture; call this from a
  /// global pointer listener to start any pending BGM.
  void unlock() {
    if (_unlocked) return;
    _unlocked = true;
    _applyDesiredBgm();
  }

  void playPlaceUnit({bool enabled = true, double volume = 1.0}) {
    _safePlay(placeUnitFile, enabled, volume);
  }

  void playEnemyDefeated({bool enabled = true, double volume = 1.0}) {
    _safePlay(enemyDefeatedFile, enabled, volume);
  }

  void playWaveStart({bool enabled = true, double volume = 1.0}) {
    _safePlay(waveStartFile, enabled, volume);
  }

  void playVictory({bool enabled = true, double volume = 1.0}) {
    _safePlay(victoryFile, enabled, volume);
  }

  void playDefeat({bool enabled = true, double volume = 1.0}) {
    _safePlay(defeatFile, enabled, volume);
  }

  void playBgm(AudioTrack track, {bool enabled = true, double volume = 0.45}) {
    _desiredTrack = track;
    _bgmEnabled = enabled;
    _bgmLevel = volume.clamp(0.0, 1.0).toDouble();
    if (!_unlocked) return;
    _applyDesiredBgm();
  }

  /// Applies live Settings changes to the current BGM track.
  void syncBgm({required bool enabled, required double volume}) {
    _bgmEnabled = enabled;
    _bgmLevel = volume.clamp(0.0, 1.0).toDouble();
    if (!_unlocked) return;
    _applyDesiredBgm();
  }

  void _applyDesiredBgm() {
    final track = _desiredTrack;
    if (track == null) return;
    if (!_bgmEnabled || _bgmLevel <= 0) {
      _stopActiveBgm();
      return;
    }
    final file = _fileFor(track);
    if (_activeFile == file) {
      _safeBgm(() => _bgmVolume(_bgmLevel));
      return;
    }
    _activeFile = file;
    _safeBgm(() => _bgmPlay(file, _bgmLevel));
  }

  String _fileFor(AudioTrack track) => switch (track) {
    AudioTrack.menu => menuBgmFile,
    AudioTrack.battleWave1 => battleWave1File,
    AudioTrack.battleWave2 => battleWave2File,
    AudioTrack.battleWave3 => battleWave3File,
    AudioTrack.victory => victoryBgmFile,
    AudioTrack.defeat => defeatBgmFile,
  };

  void _stopActiveBgm() {
    if (_activeFile == null) return;
    _activeFile = null;
    _safeBgm(_bgmStop);
  }

  Future<void> dispose() async {
    _activeFile = null;
    try {
      await _bgmStop();
    } catch (_) {
      // Ignore teardown failures.
    }
  }

  void _safePlay(String file, bool enabled, double volume) {
    if (!enabled || volume <= 0) return;
    final clamped = volume.clamp(0.0, 1.0).toDouble();
    try {
      _player(
        file,
        clamped,
      ).then<void>((_) {}, onError: (Object _, StackTrace _) {});
    } catch (_) {
      // Ignore playback failures entirely.
    }
  }

  void _safeBgm(Future<void> Function() action) {
    try {
      action().then<void>((_) {}, onError: (Object _, StackTrace _) {});
    } catch (_) {
      // Ignore BGM failures entirely.
    }
  }

  static Future<void> _flamePlayer(String file, double volume) async {
    await FlameAudio.play(file, volume: volume);
  }

  static Future<void> _flamePreloader(List<String> files) async {
    await FlameAudio.audioCache.loadAll(files);
  }

  static Future<void> _flameBgmPlay(String file, double volume) async {
    await FlameAudio.bgm.initialize();
    await FlameAudio.bgm.play(file, volume: volume);
  }

  static Future<void> _flameBgmStop() async {
    await FlameAudio.bgm.stop();
  }

  static Future<void> _flameBgmVolume(double volume) async {
    await FlameAudio.bgm.audioPlayer.setVolume(volume);
  }
}
