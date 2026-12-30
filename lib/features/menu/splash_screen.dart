import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import '../../core/unit_profile.dart';
import 'menu_art.dart';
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
      backgroundColor: menuNight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: OutpostSky()),
          Image.asset(
            'assets/images/arena/pos-merapi.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.45),
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xf20a101b),
                  Color(0xab0a101b),
                  Color(0x100a101b),
                  Color(0x520a101b),
                  menuNight,
                ],
                stops: [0, .29, .51, .75, 1],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                final portrait = h > w;
                final side = math.min(w * .47, h * .39);
                final logoWidth = math.min(w * .91, h * .91);
                final footer = h < 480 ? 8.0 : 22.0;
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: h * (portrait ? .13 : .085),
                      child: GameLogo(width: logoWidth),
                    ),
                    Positioned(
                      bottom: math.max(footer + 48, h * (portrait ? .25 : .16)),
                      child: SizedBox(
                        width: math.min(w, h * 1.22),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _Fighter(profile: UnitProfile.masFaiz, side: side),
                            _Fighter(profile: UnitProfile.amba, side: side),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: footer,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          if (w >= 600) const SizedBox(width: 112),
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: math.min(w * .48, 350.0),
                                child: const _Countdown(),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: math.min(112, w * .38),
                            child: TextButton(
                              onPressed: openMenu,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                foregroundColor: menuAmber,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                shape: const RoundedRectangleBorder(),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Lewati',
                                      style: TextStyle(
                                        fontFamily: pixel,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.fast_forward_sharp, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Fighter extends StatelessWidget {
  const _Fighter({required this.profile, required this.side});
  final UnitProfile profile;
  final double side;

  @override
  Widget build(BuildContext context) {
    final entry = roster.firstWhere((e) => e.profile == profile);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: side * .68,
          height: side * .085,
          decoration: const BoxDecoration(
            color: Color(0xb3050912),
            borderRadius: BorderRadius.all(Radius.elliptical(150, 24)),
          ),
        ),
        CharacterSprite(entry, size: side, animate: true),
      ],
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    const steps = 20;
    return Semantics(
      label: 'Membuka menu',
      child: TweenAnimationBuilder<int>(
        tween: StepTween(begin: 0, end: steps),
        duration: SplashScreen.duration,
        builder: (context, filled, _) => Row(
          spacing: 3,
          children: [
            for (var i = 0; i < steps; i++)
              Expanded(
                child: ColoredBox(
                  color: i < filled ? menuAmber : menuBorder,
                  child: const SizedBox(height: 6),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
