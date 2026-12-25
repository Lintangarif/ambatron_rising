import 'dart:math' as math;

import 'package:flutter/material.dart';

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
