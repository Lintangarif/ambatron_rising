import 'package:ambatron_rising/game/audio_service.dart';
import 'package:ambatron_rising/screens/settings_screen.dart';
import 'package:ambatron_rising/state/audio_provider.dart';
import 'package:ambatron_rising/state/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Settings preview SFX, sync music and update FPS', (
    tester,
  ) async {
    final samples = <double>[];
    final music = <double>[];
    final audio = AudioService(
      player: (_, volume) async => samples.add(volume),
      bgmPlay: (_, volume) async => music.add(volume),
      bgmVolume: (volume) async => music.add(volume),
      bgmStop: () async => music.add(0),
    )..playBgm(AudioTrack.menu);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [audioServiceProvider.overrideWithValue(audio)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byType(Slider).first);
    expect(samples, [.5]);
    await tap(find.text('Efek suara'));
    expect(container.read(settingsProvider).sfxEnabled, isFalse);
    await tap(find.byType(Slider).first);
    expect(samples, hasLength(1));
    await tap(find.byType(Slider).last);
    expect(music.last, .5);
    await tap(find.text('Musik latar'));
    expect(music.last, 0);
    await tap(find.text('Musik latar'));
    expect(music.last, .5);
    await tap(find.text('Tampilkan FPS'));
    expect(container.read(settingsProvider).showFps, isFalse);
  });

  testWidgets('Settings stay reachable on small screens with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.8)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    );
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      for (final label in ['Efek suara', 'Musik latar', 'Tampilkan FPS']) {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
      }
      expect(find.text('Beranda').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
