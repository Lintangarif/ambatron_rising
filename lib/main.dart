import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/game_screen.dart';
import 'screens/level_selection_screen.dart';
import 'features/menu/main_menu_screen.dart';
import 'screens/settings_screen.dart';
import 'features/menu/splash_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: AmbatronApp(),
    ),
  );
}

class AmbatronApp extends StatelessWidget {
  const AmbatronApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ambatron Rising',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/menu': (_) => const MainMenuScreen(),
        '/levels': (_) => const LevelSelectionScreen(),
        '/game': (_) => const GameScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}
