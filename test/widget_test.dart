import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/main.dart';
import 'package:ambatron_rising/features/menu/main_menu_screen.dart';
import 'package:ambatron_rising/features/menu/menu_controls.dart';
import 'package:ambatron_rising/features/menu/menu_dialogs.dart';
import 'package:ambatron_rising/features/menu/roster_poster.dart';
import 'package:ambatron_rising/features/menu/splash_screen.dart';
import 'package:ambatron_rising/features/menu/unit_archive_screen.dart';
import 'package:ambatron_rising/screens/level_selection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    expect(find.bySemanticsLabel('Ambatron Rising'), findsOneWidget);
    expect(find.byType(MainMenuScreen), findsNothing);

    await tester.pump(const Duration(milliseconds: 2799));
    expect(find.byType(MainMenuScreen), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    final menu = find.byType(MainMenuScreen);
    expect(menu, findsOneWidget);
    expect(Navigator.of(tester.element(menu)).canPop(), isFalse);
    expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('Splash can be skipped after rotation with animations off', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const SplashScreen(),
        routes: {'/menu': (_) => const Scaffold(body: Text('Beranda'))},
      ),
    );
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      tester.view.physicalSize = size;
      await tester.pump();
      expect(find.text('Lewati').hitTestable(), findsOneWidget);
      expect(find.bySemanticsLabel('Membuka menu'), findsNothing);
    }
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    await tester.pump(SplashScreen.duration);
    expect(find.text('Beranda'), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.text('Beranda'))).canPop(),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Menu opens its routes and opens unit statistics without choosing a character',
    (tester) async {
      await launchApp(tester);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(find.text('Cara Bermain'), findsOneWidget);
      await tester.ensureVisible(find.text('Arsip Unit'));
      await tester.tap(find.text('Arsip Unit'));
      await tester.pumpAndSettle();

      for (final unit in UnitType.values) {
        expect(find.byTooltip(unit.label), findsOneWidget);
      }
      for (final enemy in EnemyType.values) {
        expect(find.byTooltip(enemy.label), findsOneWidget);
      }
      expect(find.byTooltip('Amba Helm Merah'), findsOneWidget);
      expect(find.text('50 energi'), findsOneWidget);
      final heavy = find.byTooltip('Amba Heavy Hijau');
      await tester.ensureVisible(heavy);
      await tester.tap(heavy);
      await tester.pumpAndSettle();
      expect(find.text('100 HP'), findsOneWidget);
      expect(find.text('35 unit/dtk'), findsOneWidget);
      expect(find.text('50 energi'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Mulai'));

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih arena'), findsOneWidget);
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Efek suara'), findsOneWidget);
      expect(find.text('Musik latar'), findsOneWidget);
      expect(find.text('Tampilkan FPS'), findsOneWidget);
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      expect(find.text('Udah mau cabut?'), findsOneWidget);
      await tester.tap(find.byType(MenuBackButton));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Mulai').hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'Guide scrolls and exit actions match the platform on small screens',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final size in [const Size(320, 568), const Size(568, 320)]) {
        tester.view.physicalSize = size;
        Future<void> show(Widget dialog) async {
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: Scaffold(body: dialog),
            ),
          );
          await tester.pumpAndSettle();
        }

        await show(const GuideDialog());
        for (final unit in UnitType.values) {
          final name = find.text(unit.label);
          await tester.ensureVisible(name);
          await tester.pumpAndSettle();
          expect(name.hitTestable(), findsOneWidget);
        }
        expect(find.text('Tutup').hitTestable(), findsOneWidget);
        await show(const ExitDialog(android: false));
        expect(find.textContaining('tutup tab ini'), findsOneWidget);
        expect(find.text('Keluar'), findsNothing);
        expect(find.text('Kembali').hitTestable(), findsOneWidget);
        await show(const ExitDialog(android: true));
        expect(find.text('Batal').hitTestable(), findsOneWidget);
        expect(find.text('Keluar').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Arena briefing stays accessible and opens the game', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: const LevelSelectionScreen(),
        routes: {'/game': (_) => const Scaffold(body: Text('Pertempuran'))},
      ),
    );
    for (final size in [
      const Size(1280, 720),
      const Size(568, 320),
      const Size(320, 568),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text('Pos Merapi'), findsOneWidget);
      expect(find.text('100 energi awal'), findsOneWidget);
      expect(find.textContaining('Pak Vinsen, loh ya!'), findsOneWidget);
      await tester.ensureVisible(find.text('Masuk arena'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk arena').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Masuk arena'));
    await tester.pumpAndSettle();
    expect(find.text('Pertempuran'), findsOneWidget);
  });

  testWidgets('Menu keeps the poster and start action visible after rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await launchApp(tester);
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    for (final size in [
      const Size(320, 568),
      const Size(568, 320),
      const Size(1280, 720),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.byType(RosterPoster), findsOneWidget);
      expect(find.text('Mulai').hitTestable(), findsOneWidget);
      expect(find.text('Cara Bermain').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text('Cara Bermain'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pos Merapi jatuh'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai').hitTestable(), findsOneWidget);
  });

  testWidgets('Archive cycles through units with arrows, swipe and keyboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: UnitArchiveScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Unit sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('75 unit/dtk'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('50 energi'), findsOneWidget);
    await tester.flingFrom(
      tester.getCenter(find.byType(UnitArchiveScreen)),
      const Offset(-120, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.text('300 HP'), findsOneWidget);
    await tester.tap(find.byTooltip('Unit berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('120 HP'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
  });

  testWidgets('Large text leaves archive stats and portraits reachable', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: const UnitArchiveScreen(),
      ),
    );
    for (final size in [
      const Size(568, 320),
      const Size(320, 568),
      const Size(800, 600),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final courier = find.byTooltip(EnemyType.pakVinsen.label);
      await tester.ensureVisible(courier);
      await tester.pumpAndSettle();
      await tester.tap(courier);
      await tester.pumpAndSettle();
      final speed = find.text('75 unit/dtk');
      await tester.ensureVisible(speed);
      await tester.pumpAndSettle();
      expect(speed.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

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

    expect(find.text('Cara Bermain'), findsOneWidget);
    await tester.ensureVisible(find.text('Arsip Unit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arsip Unit'));
    await tester.pumpAndSettle();
    final courier = find.byTooltip(EnemyType.pakVinsen.label);
    await tester.ensureVisible(courier);
    await tester.pumpAndSettle();
    await tester.tap(courier);
    await tester.pumpAndSettle();
    expect(find.text(EnemyType.pakVinsen.label), findsOneWidget);
    expect(find.text('60 HP'), findsOneWidget);
    expect(find.text('Beranda').hitTestable(), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Mulai').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
