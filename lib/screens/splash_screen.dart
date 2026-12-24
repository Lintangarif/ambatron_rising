import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/menu_style.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(milliseconds: 1800);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.duration, _openMenu);
  }

  void _openMenu() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pushReplacementNamed('/menu');
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: menuBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const MenuBackdrop(alignment: Alignment(0.2, -0.2)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.85,
                colors: [Color(0xAF100F0E), Color(0xF5100F0E)],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AmbatronMark(size: 66),
                    const SizedBox(height: 24),
                    const Text(
                      'Ambatron Rising',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: menuInk,
                        fontSize: 42,
                        height: 1.03,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.7,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'PERTAHANAN LIMA JALUR',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: menuAmber,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: 176,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: reduceMotion
                            ? Duration.zero
                            : SplashScreen.duration,
                        builder: (context, progress, child) {
                          return LinearProgressIndicator(
                            value: progress,
                            minHeight: 3,
                            color: menuAmber,
                            backgroundColor: menuBorder,
                            borderRadius: BorderRadius.circular(3),
                            semanticsLabel: 'Membuka menu utama',
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _openMenu,
                      style: TextButton.styleFrom(foregroundColor: menuInk),
                      child: const Text('Lewati'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
