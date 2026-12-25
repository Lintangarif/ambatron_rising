import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import 'menu_palette.dart';
import 'outpost_sky.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static const duration = Duration(milliseconds: 2800);
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(SplashScreen.duration, openMenu);
  }

  void openMenu() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      timer.cancel();
      Navigator.of(context).pushReplacementNamed('/menu');
    }
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: menuBackground,
      body: LayoutBuilder(
        builder: (context, box) {
          final side = math.min(
            226.0,
            math.min(box.maxWidth * .37, box.maxHeight * .36),
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: OutpostSky()),
              Align(
                alignment: const Alignment(0, .76),
                child: SizedBox(
                  width: math.min(750.0, box.maxWidth * .94),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CharacterSprite(roster[2], size: side, animate: true),
                      CharacterSprite(roster[3], size: side, animate: true),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: const Alignment(0, -.55),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ambatron Rising',
                            style: TextStyle(
                              fontFamily: pixel,
                              color: menuInk,
                              fontSize: box.maxWidth < 600 ? 38 : 66,
                              shadows: const [
                                Shadow(
                                  offset: Offset(4, 4),
                                  color: menuBackground,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : SplashScreen.duration,
                            builder: (context, value, _) => SizedBox(
                              width: 192,
                              height: 5,
                              child: LinearProgressIndicator(
                                value: value,
                                color: menuAmber,
                                backgroundColor: menuPanel,
                                semanticsLabel: 'Membuka menu',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextButton(
                      onPressed: openMenu,
                      style: TextButton.styleFrom(
                        foregroundColor: menuInk,
                        backgroundColor: menuPanel,
                        minimumSize: const Size(100, 48),
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: const Text('Lewati'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
