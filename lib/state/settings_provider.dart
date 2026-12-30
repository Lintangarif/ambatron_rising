import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsState {
  const SettingsState({
    this.sfxEnabled = true,
    this.bgmEnabled = true,
    this.sfxVolume = 1.0,
    this.bgmVolume = 0.45,
    this.showFps = true,
  });

  final bool sfxEnabled;
  final bool bgmEnabled;
  final double sfxVolume;
  final double bgmVolume;
  final bool showFps;

  SettingsState copyWith({
    bool? sfxEnabled,
    bool? bgmEnabled,
    double? sfxVolume,
    double? bgmVolume,
    bool? showFps,
  }) {
    return SettingsState(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      bgmVolume: bgmVolume ?? this.bgmVolume,
      showFps: showFps ?? this.showFps,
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

  void setBgmVolume(double volume) {
    state = state.copyWith(bgmVolume: volume.clamp(0.0, 1.0));
  }

  void toggleShowFps(bool enabled) {
    state = state.copyWith(showFps: enabled);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
