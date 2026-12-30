import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import '../../core/enums.dart';
import '../../core/unit_profile.dart';
import 'menu_controls.dart';
import 'menu_palette.dart';

class UnitArchiveScreen extends StatefulWidget {
  const UnitArchiveScreen({super.key});

  @override
  State<UnitArchiveScreen> createState() => _UnitArchiveScreenState();
}

class _UnitArchiveScreenState extends State<UnitArchiveScreen> {
  int _selected = 0;
  final _portraits = [for (final _ in roster) GlobalKey()];

  void _select(int index) {
    setState(() => _selected = index % roster.length);
    final tile = _portraits[_selected].currentContext;
    if (tile != null) {
      Scrollable.ensureVisible(
        tile,
        alignment: .5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
      );
    }
  }

  void _previous() => _select(_selected - 1);
  void _next() => _select(_selected + 1);

  @override
  Widget build(BuildContext context) {
    final entry = roster[_selected];
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previous,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: menuNight,
          appBar: menuAppBar(context, 'Arsip Unit'),
          body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 780 && box.maxHeight >= 400;
                final sideBySide =
                    wide ||
                    (box.maxWidth >= 540 && box.maxWidth > box.maxHeight);
                final panel = _Profile(entry: entry);
                final stage = _Stage(
                  entry: entry,
                  onPrevious: _previous,
                  onNext: _next,
                );
                final picker = _picker(box, wide);
                if (sideBySide) {
                  final scene = Stack(
                    fit: StackFit.expand,
                    children: [
                      const _Backdrop(sideBySide: true),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1600),
                          child: Row(
                            children: [
                              Expanded(
                                flex: wide ? 31 : 43,
                                child: SingleChildScrollView(
                                  key: ValueKey(entry),
                                  child: panel,
                                ),
                              ),
                              Expanded(flex: 43, child: stage),
                              if (wide) Expanded(flex: 26, child: picker),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                  if (wide) return scene;
                  return Column(
                    children: [
                      Expanded(child: scene),
                      picker,
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey(entry),
                        child: Column(
                          children: [
                            SizedBox(
                              height:
                                  (box.maxHeight *
                                          (box.maxHeight < 580 ? .31 : .47))
                                      .clamp(144.0, 410.0),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  const _Backdrop(sideBySide: false),
                                  stage,
                                ],
                              ),
                            ),
                            panel,
                          ],
                        ),
                      ),
                    ),
                    picker,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _picker(BoxConstraints box, bool wide) {
    final side = wide
        ? math.min(
            (math.min(box.maxWidth, 1600) * .26 - 40) / 2,
            (box.maxHeight * .191).clamp(84.0, 154.0),
          )
        : ((box.maxWidth - 16 - 6 * (roster.length - 1)) / roster.length).clamp(
            48.0,
            box.maxHeight < 300 ? 52.0 : 80.0,
          );
    Widget tile(int i) => _Portrait(
      key: _portraits[i],
      entry: roster[i],
      selected: i == _selected,
      onTap: () => _select(i),
      side: side,
      showName: wide,
    );
    final defenders = [
      for (var i = 0; i < roster.length; i++)
        if (roster[i].profile.unit != null) tile(i),
    ];
    final attackers = [
      for (var i = 0; i < roster.length; i++)
        if (roster[i].profile.unit == null) tile(i),
    ];
    final defenderGroup = _FactionGroup(
      title: 'UNIT PEMBELA',
      count: defenders.length,
      accent: const Color(0xff5bc7c0),
      horizontal: !wide,
      children: defenders,
    );
    final attackerGroup = _FactionGroup(
      title: 'UNIT PENYERBU',
      count: attackers.length,
      accent: const Color(0xffff8b6b),
      horizontal: !wide,
      children: attackers,
    );
    if (!wide) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            defenderGroup,
            const _FactionDivider(vertical: true),
            attackerGroup,
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          defenderGroup,
          const _FactionDivider(vertical: false),
          attackerGroup,
        ],
      ),
    );
  }
}

class _FactionGroup extends StatelessWidget {
  const _FactionGroup({
    required this.title,
    required this.count,
    required this.accent,
    required this.horizontal,
    required this.children,
  });

  final String title;
  final int count;
  final Color accent;
  final bool horizontal;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 6, 7, 7),
      decoration: BoxDecoration(
        color: const Color(0xd90b131f),
        border: Border.all(color: accent.withValues(alpha: .55)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: horizontal
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 4, height: 12, color: accent),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: pixel,
                    fontSize: 10,
                    color: accent,
                    letterSpacing: .6,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count UNIT',
                  style: const TextStyle(
                    color: menuMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          if (horizontal)
            Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: children)
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: children,
            ),
        ],
      ),
    );
  }
}

class _FactionDivider extends StatelessWidget {
  const _FactionDivider({required this.vertical});
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    if (vertical) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 1, height: 22, color: menuBorder),
            const SizedBox(height: 5),
            Transform.rotate(
              angle: math.pi / 4,
              child: Container(width: 7, height: 7, color: menuAmber),
            ),
            const SizedBox(height: 5),
            Container(width: 1, height: 22, color: menuBorder),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: menuBorder)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'VS',
              style: TextStyle(
                fontFamily: pixel,
                fontSize: 10,
                color: menuAmber,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(child: Container(height: 1, color: menuBorder)),
        ],
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.sideBySide});
  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/arena/pos-merapi.webp'),
          fit: BoxFit.cover,
          opacity: .82,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: sideBySide
              ? const LinearGradient(
                  stops: [0, .25, .48, .62, .9],
                  colors: [
                    menuNight,
                    Color(0xe60a101b),
                    Color(0x210a101b),
                    Color(0x110a101b),
                    Color(0xcf0a101b),
                  ],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, menuNight],
                  stops: [.68, 1],
                ),
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.entry,
    required this.onPrevious,
    required this.onNext,
  });

  final RosterEntry entry;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = math.min(box.maxWidth * .87, box.maxHeight * .82);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (drag) {
            final speed = drag.primaryVelocity ?? 0;
            if (speed > 150) onPrevious();
            if (speed < -150) onNext();
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, size * .435),
                child: Container(
                  width: size * .64,
                  height: size * .075,
                  decoration: const BoxDecoration(
                    color: Color(0xb3050912),
                    borderRadius: BorderRadius.all(Radius.elliptical(180, 22)),
                  ),
                ),
              ),
              CharacterSprite(entry, size: size, animate: true),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _arrow(
                    Icons.chevron_left_sharp,
                    'Unit sebelumnya',
                    onPrevious,
                  ),
                  _arrow(Icons.chevron_right_sharp, 'Unit berikutnya', onNext),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback action) {
    return IconButton(
      tooltip: tooltip,
      onPressed: action,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xc00a101b),
        foregroundColor: menuAmber,
        shape: const RoundedRectangleBorder(),
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(48),
      ),
      icon: Icon(icon, size: 38),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({
    super.key,
    required this.entry,
    required this.selected,
    required this.onTap,
    required this.side,
    required this.showName,
  });

  final RosterEntry entry;
  final bool selected, showName;
  final VoidCallback onTap;
  final double side;

  @override
  Widget build(BuildContext context) {
    final defender = entry.profile.unit != null;
    final accent = defender ? const Color(0xff5bc7c0) : const Color(0xffff8b6b);
    return Semantics(
      button: true,
      selected: selected,
      label: entry.name,
      child: Tooltip(
        message: entry.name,
        excludeFromSemantics: true,
        child: Material(
          color: selected
              ? const Color(0xff674323)
              : defender
              ? const Color(0xee142631)
              : const Color(0xee2b1b1a),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: selected ? menuAmber : accent.withValues(alpha: .55),
              width: selected ? 3 : 1,
            ),
          ),
          clipBehavior: Clip.hardEdge,
          child: InkWell(
            onTap: onTap,
            hoverColor: menuAmber.withValues(alpha: .15),
            focusColor: menuAmber.withValues(alpha: .28),
            child: ExcludeSemantics(
              child: SizedBox(
                width: side,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: showName ? side * .66 : side,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          maxWidth: double.infinity,
                          maxHeight: double.infinity,
                          child: CharacterSprite(
                            entry,
                            size: side * (showName ? 1.32 : 1.8),
                          ),
                        ),
                      ),
                    ),
                    if (showName)
                      Container(
                        alignment: Alignment.center,
                        width: side,
                        color: selected
                            ? menuAmber
                            : defender
                            ? const Color(0xff10252d)
                            : const Color(0xff2c1918),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          entry.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: side < 100 ? 11 : 13,
                            fontWeight: FontWeight.bold,
                            color: selected ? menuNight : menuInk,
                            height: 1.15,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.entry});

  final RosterEntry entry;

  static final _maxHp = UnitProfile.values.map((p) => p.hp).reduce(math.max);
  static final _maxSpeed = UnitProfile.values
      .map((p) => p.speed)
      .reduce(math.max);
  static final _maxDamage = UnitProfile.values
      .map((p) => p.damage)
      .reduce(math.max);
  static final _maxCost = UnitType.values.map((u) => u.cost).reduce(math.max);

  @override
  Widget build(BuildContext context) {
    final profile = entry.profile;
    final unit = profile.unit;
    final large = MediaQuery.sizeOf(context).width >= 1080;
    final compact = MediaQuery.sizeOf(context).height < 640;
    final role = entry.role.startsWith(profile.faction)
        ? entry.role
        : '${profile.faction} · ${entry.role}';
    final description = Text(
      profile.description,
      style: TextStyle(
        color: menuInk,
        fontSize: large ? 17 : 15,
        height: compact ? 1.25 : 1.4,
      ),
    );
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          large ? 40 : 16,
          compact ? 6 : 12,
          large ? 22 : 12,
          compact ? 8 : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              entry.name,
              style: TextStyle(
                fontFamily: pixel,
                fontSize: compact
                    ? 18
                    : large
                    ? 34
                    : 23,
                height: 1.1,
                color: menuInk,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              role,
              style: TextStyle(
                color: entry.color,
                fontSize: large ? 18 : 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (!compact) ...[
              SizedBox(height: large ? 24 : 12),
              description,
              SizedBox(height: large ? 12 : 2),
            ],
            _Stat(
              icon: Icons.favorite_sharp,
              label: 'Daya tahan',
              value: '${profile.hp.toInt()} HP',
              fraction: profile.hp / _maxHp,
            ),
            if (unit != null)
              _Stat(
                icon: Icons.bolt_sharp,
                label: 'Biaya',
                value: '${unit.cost} energi',
                fraction: unit.cost / _maxCost,
              ),
            if (profile.damage > 0)
              _Stat(
                icon: Icons.gps_fixed,
                label: 'Serangan',
                value: '${profile.damage.toInt()}',
                fraction: profile.damage / _maxDamage,
              ),
            if (profile.speed > 0)
              _Stat(
                icon: Icons.fast_forward_sharp,
                label: 'Kecepatan',
                value: '${profile.speed.toInt()} unit/dtk',
                fraction: profile.speed / _maxSpeed,
              ),
            if (compact) ...[const SizedBox(height: 16), description],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.fraction,
  });

  final IconData icon;
  final String label, value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.sizeOf(context).width >= 1080;
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.sizeOf(context).height < 400
            ? 8
            : large
            ? 24
            : 14,
      ),
      child: Row(
        children: [
          Icon(icon, color: menuAmber, size: large ? 26 : 21),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 6,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: menuMuted,
                          fontSize: large ? 16 : 13,
                        ),
                      ),
                      Text(
                        value,
                        style: TextStyle(
                          color: menuInk,
                          fontSize: large ? 16 : 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  spacing: 2,
                  children: [
                    for (var i = 0; i < 12; i++)
                      Expanded(
                        child: ColoredBox(
                          color: menuBorder,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (fraction * 12 - i).clamp(0, 1),
                              child: SizedBox(
                                height: large ? 9 : 7,
                                child: const ColoredBox(color: menuAmber),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
