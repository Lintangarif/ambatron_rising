import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsState {
  const SettingsState({
    this.sfxEnabled = true,
    this.bgmEnabled = true,
    this.sfxVolume = 1.0,
  });

  final bool sfxEnabled;
  final bool bgmEnabled;
  final double sfxVolume;

  SettingsState copyWith({
    bool? sfxEnabled,
    bool? bgmEnabled,
    double? sfxVolume,
  }) {
    return SettingsState(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxVolume: sfxVolume ?? this.sfxVolume,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void toggleSfx(bool enabled) {
    state = state.copyWith(sfxEnabled: enabled);
  }

  void toggleBgm(bool enabled) {
    state = state.copyWith(bgmEnabled: enabled);
  }

  void setSfxVolume(double volume) {
    state = state.copyWith(sfxVolume: volume.clamp(0.0, 1.0));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
