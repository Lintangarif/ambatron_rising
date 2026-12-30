import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/audio_service.dart';

/// App-level audio service shared by menu, settings, and the arena.
final audioServiceProvider = Provider<AudioService>((ref) {
  final audio = AudioService();
  unawaited(audio.preload());
  ref.onDispose(() => unawaited(audio.dispose()));
  return audio;
});
