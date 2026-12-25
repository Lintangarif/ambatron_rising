import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/components/amba_walk_component.dart';

const menuBackground = Color(0xff101621);
const menuPanel = Color(0xff192332);
const menuBorder = Color(0xff354456);
const menuAmber = Color(0xffffbd63);
const menuInk = Color(0xfffaf3df);
const menuMuted = Color(0xffbec8d4);
const pixel = 'Silkscreen';

class RosterEntry {
  const RosterEntry(this.name, this.role, this.path, this.pose, this.color);
  final String name, role, path;
  final int pose;
  final Color color;
}

final roster = [
  const RosterEntry(
    'Si Imut',
    'Pemasok energi',
    'si_imut/si-imut-idle-hd.png',
    2,
    Color(0xffedc573),
  ),
  const RosterEntry(
    'Mas Fuad',
    'Penghadang',
    'mas_fuad/mas-fuad-guard-hd.png',
    2,
    Color(0xffa8bf85),
  ),
  const RosterEntry(
    'Mas Faiz',
    'Penembak',
    'mas_faiz/mas-faiz-shoot-hd.png',
    1,
    Color(0xff77dce2),
  ),
  RosterEntry(
    'Amba-Droid V1',
    'Penyerbu standar',
    'amba/${AmbaArmor.standard.spriteSheet}',
    0,
    const Color(0xff9bbdff),
  ),
  RosterEntry(
    'Amba Helm Merah',
    'Penyerbu · Helm neon',
    'amba/${AmbaArmor.redHelmet.spriteSheet}',
    0,
    const Color(0xffef9b99),
  ),
  RosterEntry(
    'Amba Heavy Hijau',
    'Penyerbu · Armor berat',
    'amba/${AmbaArmor.greenHeavy.spriteSheet}',
    0,
    const Color(0xffb0cd83),
  ),
  const RosterEntry(
    'Pak Vinsen Kurir Gelap',
    'Kurir cepat',
    'pak_vinsen/pak-vinsen-run-left.png',
    2,
    Color(0xffb7a3e3),
  ),
];

class CharacterSprite extends StatefulWidget {
  const CharacterSprite(
    this.entry, {
    super.key,
    required this.size,
    this.animate = false,
  });
  final RosterEntry entry;
  final double size;
  final bool animate;

  @override
  State<CharacterSprite> createState() => _CharacterSpriteState();
}

class _CharacterSpriteState extends State<CharacterSprite> {
  Timer? timer;
  int frame = 0;

  void sync() {
    timer?.cancel();
    frame = widget.entry.pose;
    if (widget.animate &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled) {
      timer = Timer.periodic(const Duration(milliseconds: 190), (clock) {
        setState(() => frame = (frame + 1) % 4);
        if (clock.tick == 20) clock.cancel();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry != widget.entry || oldWidget.animate != widget.animate) {
      sync();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          children: [
            Positioned(
              left: -frame * side,
              top: 0,
              width: side * 4,
              height: side,
              child: Image.asset(
                'assets/images/characters/${widget.entry.path}',
                filterQuality: FilterQuality.none,
                fit: BoxFit.fill,
                gaplessPlayback: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OutpostSky extends CustomPainter {
  const OutpostSky();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 240, size.height / 120);
    final brush = Paint()..isAntiAlias = false;
    void block(num x, num y, num w, num h, int color) {
      brush.color = Color(color);
      canvas.drawRect(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
        brush,
      );
    }

    block(0, 0, 240, 120, 0xff282940);
    block(0, 32, 240, 61, 0xff444058);
    block(0, 55, 240, 40, 0xff705165);
    block(0, 71, 240, 26, 0xff9c6770);
    for (var row = -16; row <= 16; row++) {
      final half = math.sqrt(256 - row * row).floor();
      block(169 - half, 41 + row, half * 2, 1, 0xffedac76);
    }
    for (final cloud in [
      (34, 22, 27),
      (46, 24, 29),
      (147, 49, 34),
      (183, 53, 20),
      (99, 35, 17),
    ]) {
      block(cloud.$1, cloud.$2, cloud.$3, 1, 0xff705b70);
    }
    for (var x = 0; x < 240; x += 2) {
      final y = (83 + 9 * math.sin(x / 23) + 6 * math.sin(x / 8)).round();
      block(x, y, 2, 110 - y, 0xff484457);
    }
    for (var i = 0; i < 27; i++) {
      final x = i * 10 - 5, y = 75 + (i * 17 % 22);
      block(x, y, 8, 116 - y, 0xff303341);
      if (i % 3 == 0) {
        block(x + 2, y - 8, 2, 8, 0xff303341);
        block(x + 2, y + 3, 1, 2, 0xffbc8962);
      }
    }
    block(0, 104, 240, 16, 0xff171f2a);
    block(0, 104, 240, 1, 0xff82716d);
    block(0, 108, 240, 1, 0xff37404b);
    for (var i = 0; i < 8; i++) {
      block(6 + i * 34, 115, 11, 1, 0xff50515a);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OutpostSky oldDelegate) => false;
}
