import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../characters/character_sprite.dart';
import '../characters/roster.dart';
import '../core/constants.dart';
import '../core/unit_profile.dart';
import '../features/menu/menu_art.dart';
import '../features/menu/menu_controls.dart';
import '../features/menu/menu_palette.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: menuNight,
      appBar: menuAppBar(context, 'Pilih arena'),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 540 && box.maxWidth > box.maxHeight;
            if (wide) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  const _Outpost(wide: true),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: box.maxWidth * .48,
                      child: const SingleChildScrollView(child: _Briefing()),
                    ),
                  ),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: box.maxHeight * (box.maxHeight < 600 ? .42 : .54),
                    width: double.infinity,
                    child: const _Outpost(wide: false),
                  ),
                  const Center(child: _Briefing()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Outpost extends StatelessWidget {
  const _Outpost({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(
          box.maxHeight * .47,
          box.maxWidth * (wide ? .235 : .39),
        );
        final center = box.maxWidth * (wide ? .72 : .5);
        final ground = box.maxHeight * (wide ? .17 : .12);

        Widget defender(UnitProfile profile, double offset, double depth) {
          final unit = roster.firstWhere((entry) => entry.profile == profile);
          final size = side * (1 - depth);
          return Positioned(
            left: center + side * offset - size / 2,
            bottom: ground + side * depth,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  margin: EdgeInsets.only(bottom: size * .01),
                  width: size * .57,
                  height: size * .085,
                  decoration: const BoxDecoration(
                    color: Color(0x99050912),
                    borderRadius: BorderRadius.all(Radius.elliptical(130, 18)),
                  ),
                ),
                CharacterSprite(unit, size: size),
              ],
            ),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/arena/pos-merapi.webp',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
            ),
            if (wide)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [menuNight, Color(0xeb0a101b), Color(0x000a101b)],
                    stops: [0, .29, .59],
                  ),
                ),
              ),
            defender(UnitProfile.masFaiz, -.61, .12),
            defender(UnitProfile.masFuad, .59, .08),
            defender(UnitProfile.siImut, 0, 0),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: const [Color(0x000a101b), menuNight],
                  stops: [wide ? .8 : .86, 1],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Briefing extends StatelessWidget {
  const _Briefing();

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.height < 500;
    final large = screen.width >= 1024;
    final gap = compact
        ? 10.0
        : large || screen.height >= 780
        ? 26.0
        : 16.0;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: large ? screen.width * .045 : 20,
        vertical: compact ? 8 : 16,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 510),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  'Pos Merapi',
                  style: TextStyle(
                    fontFamily: pixel,
                    fontSize: large ? 66 : 46,
                    color: menuInk,
                    height: 1.1,
                    shadows: const [
                      Shadow(color: Color(0xff745345), offset: Offset(0, 3)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: gap),
            Wrap(
              spacing: screen.width < 360 ? 12 : 22,
              runSpacing: 8,
              children: [
                _Fact(
                  Icons.grid_on_sharp,
                  '${GameConstants.gridRows} jalur × ${GameConstants.gridCols} kolom',
                ),
                _Fact(
                  Icons.bolt_sharp,
                  '${GameConstants.initialEnergy} energi awal',
                ),
              ],
            ),
            SizedBox(height: gap),
            Text(
              'Si Imut dan kawan-kawan harus tahan ${GameConstants.totalWaves} gelombang serangan Amba-Droid dan Pak Vinsen, loh ya!',
              style: TextStyle(
                color: menuInk,
                fontSize: large
                    ? 19
                    : compact
                    ? 14
                    : 16,
                height: 1.4,
              ),
            ),
            SizedBox(height: gap * 1.45),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: large ? 340 : 360,
                child: MenuAction(
                  label: 'Masuk arena',
                  icon: MenuIcon.play,
                  fontSize: large
                      ? 22
                      : compact
                      ? 15
                      : 18,
                  onTap: () => Navigator.pushNamed(context, '/game'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: menuAmber, size: 20),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              color: menuAmber,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
