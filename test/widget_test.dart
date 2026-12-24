import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ambatron_rising/main.dart';

void main() {
  testWidgets('AmbatronApp renders SplashScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AmbatronApp(),
      ),
    );

    expect(find.text('Ambatron Rising'), findsOneWidget);
  });
}
