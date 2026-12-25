import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/main.dart';
import 'package:ambatron_rising/features/menu/main_menu_screen.dart';
import 'package:ambatron_rising/features/menu/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> launchApp(WidgetTester tester) {
  return tester.pumpWidget(const ProviderScope(child: AmbatronApp()));
}

void main() {
  testWidgets('Splash opens the menu without leaving a splash route', (
    tester,
  ) async {
    await launchApp(tester);

    expect(find.text('Ambatron Rising'), findsOneWidget);
    expect(find.byType(MainMenuScreen), findsNothing);

    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    final menu = find.byType(MainMenuScreen);
    expect(menu, findsOneWidget);
    expect(Navigator.of(tester.element(menu)).canPop(), isFalse);
    expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
  });

  testWidgets(
    'Menu opens its routes and opens unit statistics without choosing a character',
    (tester) async {
      await launchApp(tester);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      for (final unit in UnitType.values) {
        expect(find.text(unit.label), findsOneWidget);
      }
      for (final enemy in EnemyType.values) {
        expect(find.text(enemy.label), findsWidgets);
      }
      expect(find.text('Amba Helm Merah'), findsOneWidget);
      final heavy = find.text('Amba Heavy Hijau');
      await tester.ensureVisible(heavy);
      await tester.tap(heavy);
      await tester.pumpAndSettle();
      expect(find.text('100 HP'), findsOneWidget);
      expect(find.text('35 unit/dtk'), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Mulai'));

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih arena'), findsOneWidget);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar dari permainan?'), findsOneWidget);
    },
  );

  testWidgets('Menu fits a narrow viewport and scrolls to the roster', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await launchApp(tester);
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(EnemyType.pakVinsen.label), 160);

    expect(find.text(EnemyType.pakVinsen.label).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
