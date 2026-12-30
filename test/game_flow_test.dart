import 'package:ambatron_rising/main.dart';
import 'package:ambatron_rising/game/ambatron_game.dart';
import 'package:flame/game.dart' show GameWidget;
import 'package:ambatron_rising/screens/game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Deck stays above the field and charges only for placement', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: GameScreen())),
    );
    final field = find.byType(GameWidget<AmbatronGame>);
    for (final size in [
      const Size(320, 568),
      const Size(568, 320),
      const Size(1280, 720),
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      for (final label in ['Si Imut', 'Mas Fuad', 'Mas Faiz']) {
        final card = find.text(label);
        expect(card.hitTestable(), findsOneWidget);
        expect(
          tester.getBottomLeft(card).dy,
          lessThan(tester.getTopLeft(field).dy),
        );
      }
      expect(tester.getBottomLeft(field).dy, lessThanOrEqualTo(size.height));
    }
    final game = tester.widget<GameWidget<AmbatronGame>>(field).game!;
    await tester.tap(find.text('Si Imut'));
    await tester.pump();
    expect(game.selection()?.label, 'Si Imut');
    await tester.tap(find.text('Si Imut'));
    await tester.pump();
    expect(game.selection(), isNull);
    await tester.tap(find.text('Mas Fuad'));
    await tester.pump();
    expect(find.bySemanticsLabel('100 energi'), findsOneWidget);
    game.place(2, 4);
    await tester.pump();
    expect(find.bySemanticsLabel('25 energi'), findsOneWidget);
    await tester.tap(find.text('Mas Faiz'));
    await tester.pump();
    expect(find.text('Energi belum cukup untuk Mas Faiz.'), findsOneWidget);
    expect(game.selection(), isNull);
    expect(find.bySemanticsLabel('25 energi'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pump();
    expect(find.textContaining('Mode hapus'), findsOneWidget);
    game.place(2, 4);
    await tester.pump();
    expect(find.bySemanticsLabel('100 energi'), findsOneWidget);
    expect(find.textContaining('dihapus'), findsOneWidget);
    expect(game.cells.containsKey((2, 4)), isFalse);
  });

  testWidgets('Game screen pauses, blocks cards, and resumes once', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          initialRoute: '/game',
          routes: {'/game': (_) => const GameScreen()},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.textContaining('Gelombang 1 / 3'), findsOneWidget);
    expect(find.bySemanticsLabel('100 energi'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Jeda'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(find.text('Mulai ulang'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    final card = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Si Imut'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(card.onPressed, isNull);

    await tester.tap(find.text('Lanjutkan'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Lanjutkan'), findsNothing);

    await tester.tap(find.byTooltip('Jeda'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Mulai ulang'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Gelombang 1 / 3'), findsOneWidget);
    expect(find.bySemanticsLabel('100 energi'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Leaving from Pause returns to Menu without Splash', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          initialRoute: '/game',
          routes: {
            '/menu': (_) => const Scaffold(body: Text('MENU')),
            '/game': (_) => const GameScreen(),
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    await tester.tap(find.byTooltip('Jeda'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Keluar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('MENU'), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ambatron app still builds', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AmbatronApp()));
    expect(find.byType(AmbatronApp), findsOneWidget);
  });
}
