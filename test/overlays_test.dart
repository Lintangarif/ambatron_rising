import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/game/ambatron_game.dart';
import 'package:ambatron_rising/overlays/game_over_overlay.dart';
import 'package:ambatron_rising/overlays/pause_overlay.dart';
import 'package:ambatron_rising/overlays/result_overlay.dart';
import 'package:ambatron_rising/state/game_status_provider.dart';
import 'package:ambatron_rising/state/score_provider.dart';
import 'package:ambatron_rising/state/wave_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

AmbatronGame fakeGame() =>
    AmbatronGame(selection: () => null, spend: (_) => false, earn: (_) {});

void main() {
  testWidgets('Result overlay shows win facts and achievements', (
    tester,
  ) async {
    var restarted = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameStatusProvider.overrideWith(GameStatusNotifier.new),
          scoreProvider.overrideWith(ScoreNotifier.new),
          waveProvider.overrideWith(WaveNotifier.new),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ResultOverlay(
              game: fakeGame(),
              onRestart: () => restarted = true,
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ResultOverlay)),
    );
    container.read(gameStatusProvider.notifier).setStatus(GameStatus.won);
    container.read(scoreProvider.notifier).addEnemyDefeated();
    container.read(waveProvider.notifier).completeWave();
    container.read(waveProvider.notifier).completeWave();
    container.read(waveProvider.notifier).completeWave();
    await tester.pump();

    expect(find.text('Kemenangan'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Penjaga Pos Merapi'), findsOneWidget);
    await tester.tap(find.text('Mulai ulang'));
    expect(restarted, isTrue);
  });

  testWidgets('Result overlay distinguishes loss and unfinished waves', (
    tester,
  ) async {
    var exited = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameStatusProvider.overrideWith(GameStatusNotifier.new),
          scoreProvider.overrideWith(ScoreNotifier.new),
          waveProvider.overrideWith(WaveNotifier.new),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ResultOverlay(game: fakeGame(), onExit: () => exited = true),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ResultOverlay)),
    );
    container.read(gameStatusProvider.notifier).setStatus(GameStatus.lost);
    container.read(waveProvider.notifier).setWave(2, 2);
    await tester.pump();

    expect(find.text('Kekalahan'), findsOneWidget);
    expect(find.text('0 / 3'), findsOneWidget);
    expect(find.text('Penjaga Pos Merapi'), findsNothing);
    expect(find.textContaining('hingga gelombang 2'), findsOneWidget);
    await tester.tap(find.text('Menu'));
    expect(exited, isTrue);
  });

  testWidgets('Game Over overlay shows score and opens result', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [scoreProvider.overrideWith(ScoreNotifier.new)],
        child: MaterialApp(
          home: Scaffold(
            body: GameOverOverlay(
              game: fakeGame(),
              onShowResult: () => opened = true,
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameOverOverlay)),
    );
    container.read(scoreProvider.notifier).addEnemyDefeated();
    await tester.pump();
    expect(find.text('Game Over'), findsOneWidget);
    expect(find.text('Skor akhir'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.text('Lihat hasil'));
    expect(opened, isTrue);
  });

  testWidgets(
    'Battle actions remain reachable on a small canvas with large text',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 165);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final game = fakeGame();
      void tap() {}
      final screens = [
        (
          PauseOverlay(game: game, onResume: tap, onRestart: tap, onExit: tap),
          ['Lanjutkan', 'Mulai ulang', 'Keluar'],
        ),
        (
          GameOverOverlay(
            game: game,
            onShowResult: tap,
            onRestart: tap,
            onExit: tap,
          ),
          ['Lihat hasil', 'Mulai ulang', 'Menu'],
        ),
        (
          ResultOverlay(game: game, onRestart: tap, onExit: tap),
          ['Mulai ulang', 'Menu'],
        ),
      ];
      for (final (screen, labels) in screens) {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.6)),
                child: child!,
              ),
              home: Scaffold(body: screen),
            ),
          ),
        );
        for (final label in labels) {
          await tester.ensureVisible(find.text(label));
          await tester.pumpAndSettle();
          expect(find.text(label).hitTestable(), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    },
  );
}
