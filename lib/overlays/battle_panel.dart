import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../characters/character_sprite.dart';
import '../characters/roster.dart';
import '../core/unit_profile.dart';
import '../features/menu/menu_art.dart';
import '../features/menu/menu_controls.dart';
import '../features/menu/menu_palette.dart';

const defeatColor = Color(0xffff927e);

class BattlePanel extends StatelessWidget {
  const BattlePanel({
    super.key,
    required this.title,
    required this.character,
    required this.details,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.onExit,
    this.onRestart,
    this.exitLabel = 'Menu',
    this.accent = menuAmber,
  });

  final String title, primaryLabel, exitLabel;
  final IconData primaryIcon;
  final UnitProfile character;
  final Color accent;
  final Widget details;
  final VoidCallback? onPrimary, onExit, onRestart;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xb809101b),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 390),
          child: LayoutBuilder(
            builder: (context, box) {
              final small = box.maxWidth < 560 || box.maxHeight < 300;
              final pad = small ? 8.0 : 28.0;
              final info = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: pixel,
                          fontSize: small ? 23 : 42,
                          color: accent,
                          height: 1.1,
                          shadows: const [
                            Shadow(color: menuNight, offset: Offset(0, 3)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: small ? 6 : 12),
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      color: menuInk,
                      fontSize: small ? 12 : 16,
                      height: 1.3,
                    ),
                    child: details,
                  ),
                ],
              );
              final actions = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: onPrimary,
                    style:
                        TextButton.styleFrom(
                          foregroundColor: menuNight,
                          minimumSize: Size(48, small ? 48 : 54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 6,
                          ),
                          shape: const RoundedRectangleBorder(),
                          textStyle: TextStyle(
                            fontFamily: pixel,
                            fontSize: small ? 13 : 17,
                          ),
                        ).copyWith(
                          backgroundBuilder: (context, states, child) =>
                              CustomPaint(
                                painter: PixelButtonFace(
                                  pressed: states.contains(WidgetState.pressed),
                                  highlighted:
                                      states.contains(WidgetState.focused) ||
                                      states.contains(WidgetState.hovered),
                                ),
                                child: child,
                              ),
                        ),
                    icon: Icon(primaryIcon, size: 20),
                    label: Text(primaryLabel, textAlign: TextAlign.center),
                  ),
                  if (!small) const SizedBox(height: 6),
                  if (onRestart != null)
                    _Secondary(
                      label: 'Mulai ulang',
                      icon: Icons.refresh_sharp,
                      onTap: onRestart,
                    ),
                  MenuBackButton(label: exitLabel, onPressed: onExit),
                ],
              );
              return DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: accent, width: 3)),
                  color: menuNight,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      top: 3,
                      child: _Scene(character: character, small: small),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: pad, right: pad, top: 3),
                      child: small
                          ? Row(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(child: info),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: math.min(194, box.maxWidth * .44),
                                  child: SingleChildScrollView(child: actions),
                                ),
                              ],
                            )
                          : Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: box.maxWidth * .49,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      info,
                                      const SizedBox(height: 20),
                                      actions,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({required this.character, required this.small});
  final UnitProfile character;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(box.maxHeight * .78, box.maxWidth * .43);
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/arena/pos-merapi.webp',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
            ),
            if (small)
              const ColoredBox(color: Color(0xdc0a101b))
            else ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [menuNight, Color(0xf20a101b), Color(0x000a101b)],
                    stops: [0, .4, .73],
                  ),
                ),
              ),
              Positioned(
                right: box.maxWidth * .22 - side / 2,
                bottom: box.maxHeight * .07,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      width: side * .62,
                      height: side * .085,
                      decoration: const BoxDecoration(
                        color: Color(0xaa050912),
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(120, 18),
                        ),
                      ),
                    ),
                    CharacterSprite(
                      roster.firstWhere((e) => e.profile == character),
                      size: side,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Secondary extends StatelessWidget {
  const _Secondary({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: menuInk,
        overlayColor: menuAmber,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(),
      ),
      icon: Icon(icon, color: menuAmber, size: 18),
      label: Text(label),
    );
  }
}

class BattleStats extends StatelessWidget {
  const BattleStats({super.key, required this.values});
  final Map<String, String> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stat in values.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 6,
              children: [
                Text(stat.key, style: const TextStyle(color: menuMuted)),
                Text(
                  stat.value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
