import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../core/constants.dart';

/// PvZ-style real pixel-art Pos Merapi battlefield.
///
/// The playable 5 x 9 grid stays anchored at (0, 0)..(widthPx, heightPx) so
/// cell coordinates, unit placement, and enemy breach checks (x <= 0) stay
/// invariant. Pos Merapi stands directly to the left of column 0
/// (`x: -baseWidth..0`), a pixel Merapi dusk horizon sits above
/// (`y: -skylineHeight..0`), and invaders enter from the street on the right
/// (`x: widthPx..widthPx + entryWidth`).
class ArenaGridComponent extends PositionComponent with TapCallbacks {
  static const baseWidth = 176.0;
  static const entryWidth = 64.0;
  static const skylineHeight = 96.0;
  static const cell = 80.0;
  static const widthPx = cell * GameConstants.gridCols;
  static const heightPx = cell * GameConstants.gridRows;
  static const sceneWidth = baseWidth + widthPx + entryWidth;
  static const sceneHeight = skylineHeight + heightPx;

  final void Function(int row, int column) place;

  ArenaGridComponent(this.place) : super(size: Vector2(widthPx, heightPx));

  static Vector2 cellCenter(int row, int column) =>
      Vector2((column + .5) * cell, (row + .5) * cell);

  @override
  void onTapDown(TapDownEvent event) {
    final p = event.localPosition;
    if (p.x < 0 || p.x >= widthPx || p.y < 0 || p.y >= heightPx) return;
    place((p.y / cell).floor(), (p.x / cell).floor());
  }

  late final Picture _scene = _buildScenePicture();
  final Paint _animPaint = Paint()..isAntiAlias = false;
  double _animTime = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPicture(_scene);
    _renderAnimatedDetails(canvas);
  }

  void _renderAnimatedDetails(Canvas canvas) {
    // Waving pixel Merah Putih flag atop Pos Merapi watchtower.
    final wave = ((_animTime * 3.2).floor()) % 4;
    final dy1 = wave == 1 ? -2.0 : (wave == 3 ? 2.0 : 0.0);
    final dy2 = wave == 2 ? -2.0 : (wave == 0 ? 2.0 : 0.0);
    const fx = -132.0;
    const fy = -88.0;

    // Red top half (3 waving pixel segments)
    _animPaint.color = const Color(0xffd94141);
    canvas.drawRect(const Rect.fromLTWH(fx, fy, 10, 6), _animPaint);
    canvas.drawRect(Rect.fromLTWH(fx + 10, fy + dy1, 10, 6), _animPaint);
    canvas.drawRect(Rect.fromLTWH(fx + 20, fy + dy2, 10, 6), _animPaint);

    // White bottom half
    _animPaint.color = const Color(0xfff5efe2);
    canvas.drawRect(const Rect.fromLTWH(fx, fy + 6, 10, 6), _animPaint);
    canvas.drawRect(Rect.fromLTWH(fx + 10, fy + 6 + dy1, 10, 6), _animPaint);
    canvas.drawRect(Rect.fromLTWH(fx + 20, fy + 6 + dy2, 10, 6), _animPaint);

    // Subtle cyan energy defense line right in front of Pos Merapi (x = -4).
    final pulse = 0.55 + 0.35 * math.sin(_animTime * 4.0);
    final alpha = (pulse * 255).round().clamp(0, 255);
    _animPaint.color = Color.fromARGB(alpha, 102, 232, 224);
    for (var row = 0; row < GameConstants.gridRows; row++) {
      final y = row * cell;
      canvas.drawRect(Rect.fromLTWH(-4, y + 10, 2, cell - 20), _animPaint);
    }

    // Blinking red warning LEDs on the right-side invader entry curb.
    final alertOn = ((_animTime * 2.0).floor()).isEven;
    _animPaint.color = alertOn
        ? const Color(0xffff6358)
        : const Color(0xff6b2626);
    for (var row = 0; row <= GameConstants.gridRows; row++) {
      final y = (row * cell - 4).clamp(4.0, heightPx - 10.0);
      canvas.drawRect(Rect.fromLTWH(widthPx + 6, y, 4, 4), _animPaint);
    }
  }

  Picture _buildScenePicture() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final brush = Paint()..isAntiAlias = false;

    void rect(double x, double y, double w, double h, int color) {
      brush.color = Color(color);
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), brush);
    }

    _drawHorizon(rect);
    _drawCourtyardGrid(rect);
    _drawEnemyApproachRoad(rect);
    _drawPosMerapiFortress(rect);

    return recorder.endRecording();
  }

  void _drawHorizon(void Function(double, double, double, double, int) rect) {
    const left = -baseWidth;
    const totalW = sceneWidth;

    // Stepped twilight sky bands (pixel art dusk palette).
    rect(left, -96, totalW, 24, 0xff161b2e);
    rect(left, -72, totalW, 20, 0xff262840);
    rect(left, -52, totalW, 16, 0xff443d58);
    rect(left, -36, totalW, 14, 0xff6e4d62);
    rect(left, -22, totalW, 12, 0xff9f6465);
    rect(left, -10, totalW, 10, 0xffcf8b62);

    // Pixel stars in upper sky.
    const stars = [
      (-148.0, -88.0),
      (-80.0, -84.0),
      (28.0, -88.0),
      (92.0, -76.0),
      (164.0, -84.0),
      (236.0, -88.0),
      (388.0, -84.0),
      (452.0, -76.0),
      (524.0, -88.0),
      (612.0, -80.0),
      (708.0, -88.0),
      (756.0, -76.0),
    ];
    for (final (sx, sy) in stars) {
      rect(sx, sy, 4, 4, 0xffd9d4c7);
    }

    // Pixel setting sun with stepped circular rows.
    const sunCx = 548.0;
    const sunCy = -32.0;
    const sunR = 20;
    for (var dy = -sunR; dy <= sunR; dy += 4) {
      final half = math.sqrt(sunR * sunR - dy * dy);
      final snapped = (half / 4).floor() * 4.0;
      if (snapped > 0) {
        rect(sunCx - snapped, sunCy + dy, snapped * 2, 4, 0xfff3be76);
      }
    }
    // Sun inner highlight band.
    rect(sunCx - 12, sunCy - 8, 24, 4, 0xffffdca0);

    // Stepped pixel clouds.
    const clouds = [
      (64.0, -68.0, 64.0),
      (84.0, -72.0, 36.0),
      (396.0, -60.0, 76.0),
      (412.0, -64.0, 44.0),
      (616.0, -56.0, 56.0),
    ];
    for (final (cx, cy, cw) in clouds) {
      rect(cx, cy, cw, 4, 0xff5a4a66);
      rect(cx + 8, cy + 4, cw - 12, 4, 0xff7b5a6c);
    }

    // Gunung Merapi volcanic silhouette behind the battlefield.
    const peakX = 280.0;
    const peakY = -80.0;
    for (var x = 84.0; x <= 476.0; x += 4) {
      final dist = (x - peakX).abs();
      final slope = math.max(0.0, 1.0 - dist / 196.0);
      final h = (slope * slope * 64.0 + slope * 16.0);
      final snappedH = (h / 4).floor() * 4.0;
      if (snappedH <= 0) continue;
      final topY = (-16.0 - snappedH).clamp(peakY, -16.0);
      // Crater flat notch right at peak.
      final craterAdjusted = dist < 10 ? peakY + 4 : topY;
      final isSunlitSide = x >= peakX + 8;
      rect(x, craterAdjusted, 4, -craterAdjusted, 0xff27273b);
      if (isSunlitSide && dist < 140) {
        rect(x, craterAdjusted, 4, 8, 0xff594558);
      }
    }
    // Subtle pixel volcanic smoke drifting right from Merapi crater.
    rect(peakX - 4, peakY - 4, 12, 4, 0xff524c63);
    rect(peakX + 4, peakY - 8, 20, 4, 0xff625970);
    rect(peakX + 16, peakY - 12, 24, 4, 0xff49445c);

    // Distant silhouette ridges & cyberpunk outpost skyline on the right.
    for (var x = 0.0; x < widthPx + entryWidth; x += 8) {
      final ridgeH = 16 + ((x * 0.13).toInt() * 7 % 16);
      rect(x, -ridgeH.toDouble(), 8, ridgeH.toDouble(), 0xff222536);
    }
    const towers = [
      (452.0, 36.0, 16.0),
      (476.0, 28.0, 12.0),
      (500.0, 44.0, 16.0),
      (592.0, 40.0, 20.0),
      (620.0, 32.0, 16.0),
      (704.0, 48.0, 20.0),
      (732.0, 36.0, 16.0),
      (756.0, 44.0, 24.0),
    ];
    for (final (tx, th, tw) in towers) {
      rect(tx, -th, tw, th, 0xff1c2131);
      // Tiny glowing pixel windows.
      for (var wy = -th + 6; wy < -16; wy += 8) {
        rect(tx + 4, wy, 4, 4, 0xffc88c52);
        if (tw >= 20) rect(tx + 12, wy, 4, 4, 0xff58a6ad);
      }
    }

    // Pixel Monas landmark on right horizon.
    rect(662, -20, 28, 8, 0xff2e3447);
    rect(670, -60, 12, 40, 0xff3b4257);
    rect(672, -60, 4, 40, 0xff525a70);
    rect(668, -64, 16, 4, 0xff687187);
    rect(672, -72, 8, 8, 0xffffbd63);
    rect(674, -76, 4, 4, 0xffffe599);

    // North perimeter defense wall separating horizon from Lane 0 (y = -16..0).
    rect(0, -16, widthPx + entryWidth, 16, 0xff1e2736);
    rect(0, -16, widthPx + entryWidth, 4, 0xff465669);
    rect(0, -4, widthPx + entryWidth, 4, 0xff121924);
    for (var col = 0; col < GameConstants.gridCols; col++) {
      final bx = col * cell;
      // Stone post & cyan beacon strip aligned with grid columns.
      rect(bx, -18, 8, 18, 0xff364557);
      rect(bx + 2, -14, 4, 4, 0xff62d4ce);
      rect(bx + 24, -10, 32, 2, 0xff2c3a4c);
    }
  }

  void _drawCourtyardGrid(
    void Function(double, double, double, double, int) rect,
  ) {
    for (var row = 0; row < GameConstants.gridRows; row++) {
      for (var col = 0; col < GameConstants.gridCols; col++) {
        final x = col * cell;
        final y = row * cell;
        final isEvenCell = (row + col).isEven;
        final isEvenRow = row.isEven;

        // PvZ-inspired clear checkerboard lanes in Pos Merapi pixel-stone tones.
        final baseColor = isEvenRow
            ? (isEvenCell ? 0xff28424b : 0xff20363f)
            : (isEvenCell ? 0xff243b44 : 0xff1c3038);
        rect(x, y, cell, cell, baseColor);

        // Crisp 2px pixel stone bevel (top/left light, bottom shadow).
        rect(x, y, cell, 2, isEvenCell ? 0xff385b66 : 0xff2e4b56);
        rect(x, y, 2, cell, isEvenCell ? 0xff31505b : 0xff28424d);
        rect(x, y + cell - 4, cell, 4, 0xff14232b);

        // Pixel flagstone paver sub-seams (handcrafted tiled courtyard look).
        rect(x + 4, y + 38, cell - 8, 2, 0xff1a2c35);
        rect(x + 38, y + 4, 2, 34, 0xff1a2c35);
        rect(x + 22, y + 40, 2, 34, 0xff1a2c35);
        rect(x + 56, y + 40, 2, 34, 0xff1a2c35);

        // Deterministic pixel moss tufts & subtle weathered stone pixels.
        final hash = (row * 17 + col * 31) % 11;
        if (hash == 0 || hash == 4) {
          // Small moss pixel cluster near corner.
          rect(x + 6, y + 6, 8, 4, 0xff3b6352);
          rect(x + 8, y + 4, 4, 4, 0xff4f7d65);
        } else if (hash == 2 || hash == 7) {
          // Subtle rain-damp glint pixel strip.
          rect(x + 46, y + 14, 14, 2, 0xff3b6472);
          rect(x + 50, y + 18, 8, 2, 0xff325663);
        } else if (hash == 5 || hash == 9) {
          // Small stone pebble pixels.
          rect(x + 12, y + 58, 6, 4, 0xff34525d);
          rect(x + 62, y + 54, 4, 4, 0xff182a33);
        }

        // Subtle tactical corner bracket pips so every cell is easy to target.
        rect(x + 4, y + 4, 6, 2, 0xff4b737d);
        rect(x + 4, y + 4, 2, 6, 0xff4b737d);

        // Col 0 (Si Imut backline): warm amber defense threshold marks next to Pos Merapi.
        if (col == 0) {
          rect(x + 2, y + 8, 4, 12, 0xffb38644);
          rect(x + 2, y + cell - 22, 4, 12, 0xffb38644);
          // Warm porch lantern light spill from Pos Merapi onto col 0.
          rect(x + 2, y + 26, 12, 28, isEvenCell ? 0x22ffbd63 : 0x1affbd63);
        }

        // Col 8 (frontline): subtle caution notch where invaders step in.
        if (col == GameConstants.gridCols - 1) {
          rect(x + cell - 6, y + 10, 4, 10, 0xff945348);
          rect(x + cell - 6, y + cell - 22, 4, 10, 0xff945348);
        }
      }

      // Clear horizontal lane divider strip between rows.
      if (row > 0) {
        for (var dx = 8.0; dx < widthPx; dx += 24) {
          rect(dx, row * cell - 1, 10, 2, 0xff3c5e69);
        }
      }
    }
  }

  void _drawEnemyApproachRoad(
    void Function(double, double, double, double, int) rect,
  ) {
    const x0 = widthPx;
    // Cracked dark asphalt road where invaders march in from the right.
    rect(x0, 0, entryWidth, heightPx, 0xff18202c);
    // Raised pixel stone curb separating the street from col 8.
    rect(x0, 0, 10, heightPx, 0xff3b4759);
    rect(x0, 0, 2, heightPx, 0xff57677d);
    rect(x0 + 8, 0, 2, heightPx, 0xff121821);

    // Hazard stripe segments on curb + left-pointing invader entry arrows per lane.
    for (var row = 0; row < GameConstants.gridRows; row++) {
      final y = row * cell;
      // Alternating rust/amber curb paint.
      for (var k = 0; k < 4; k++) {
        rect(x0 + 2, y + 8 + k * 18, 6, 10, k.isEven ? 0xffa65743 : 0xff2b3442);
      }

      // Pixel left arrow (<) on road showing enemy approach direction.
      final ay = y + 36;
      const ax = x0 + 26.0;
      rect(ax, ay + 4, 4, 4, 0xff8f4844);
      rect(ax + 4, ay, 4, 4, 0xff8f4844);
      rect(ax + 4, ay + 8, 4, 4, 0xff8f4844);
      rect(ax + 8, ay - 4, 4, 4, 0xff6e3838);
      rect(ax + 8, ay + 12, 4, 4, 0xff6e3838);
      rect(ax + 12, ay + 4, 14, 4, 0xff5c3336);

      // Subtle dashed road line near right edge.
      rect(x0 + 52, y + 18, 4, 36, 0xff384457);
    }
  }

  void _drawPosMerapiFortress(
    void Function(double, double, double, double, int) rect,
  ) {
    const left = -baseWidth; // -176

    // --- 1. Main fortress basalt body behind all 5 lanes (x: -176..-16) ---
    rect(left, 20, 160, heightPx - 20, 0xff242d3d);
    // Right bevelled front facade wall facing the courtyard.
    rect(-28, 20, 16, heightPx - 20, 0xff364357);
    rect(-16, 20, 4, heightPx - 20, 0xff4b5c73);

    // Stone masonry brick pattern across the fortress wall.
    for (var y = 24.0; y < heightPx; y += 16) {
      rect(left, y, 160, 2, 0xff19202d);
      final stagger = ((y ~/ 16).isEven) ? 0.0 : 16.0;
      for (var x = left + stagger; x < -20; x += 32) {
        rect(x, y, 2, 16, 0xff1b2331);
      }
    }

    // --- 2. Tiered Javanese Joglo-Cyberpunk Roof (y: -76..24) ---
    // Lower main roof eaves.
    rect(left, 4, 168, 20, 0xff312c3e);
    rect(left, 0, 164, 6, 0xff473e54);
    rect(left, 20, 168, 4, 0xff191a26);
    // Glowing amber trim under roof eaves.
    rect(left, 16, 164, 4, 0xffd4964c);
    // Roof tile vertical ribs.
    for (var x = left + 8; x < -12; x += 12) {
      rect(x, 4, 4, 12, 0xff252130);
    }

    // Middle Joglo roof tier.
    rect(left + 12, -24, 136, 24, 0xff3a3247);
    rect(left + 16, -28, 128, 6, 0xff564861);
    rect(left + 12, -4, 136, 4, 0xff1e1b29);
    for (var x = left + 20; x < -32; x += 12) {
      rect(x, -22, 4, 18, 0xff2b2538);
    }
    // Glowing cyan accent vents between roof tiers.
    rect(left + 24, -10, 112, 4, 0xff49b8ba);

    // Upper Joglo peak (pendopo crown).
    rect(left + 36, -46, 88, 18, 0xff423850);
    rect(left + 48, -58, 64, 12, 0xff4f425c);
    rect(left + 60, -68, 40, 10, 0xff62506b);
    // Golden Javanese finial (mustaka) at peak.
    rect(left + 72, -74, 16, 6, 0xffd99c4e);
    rect(left + 76, -82, 8, 8, 0xffffbd63);
    rect(left + 78, -86, 4, 4, 0xffffe599);

    // Watchtower flagpole on left side (animated flag renders in _renderAnimatedDetails).
    rect(-136, -90, 4, 44, 0xff8a96a8);
    rect(-138, -92, 8, 4, 0xffffbd63);

    // --- 3. Upper & Lower Watch Windows / Bastion Bunkers (Lanes 1 & 5) ---
    for (final wy in [36.0, 324.0]) {
      // Armored window frame.
      rect(left + 18, wy, 116, 44, 0xff18202c);
      rect(left + 18, wy, 116, 4, 0xff4d5d73);
      rect(left + 18, wy + 40, 116, 4, 0xff111722);
      // Three warm glowing outpost slit windows.
      for (var i = 0; i < 3; i++) {
        final wx = left + 28 + i * 34;
        rect(wx, wy + 10, 24, 22, 0xffd68e42);
        rect(wx + 4, wy + 14, 16, 14, 0xffffcc6e);
        rect(wx + 6, wy + 16, 6, 6, 0xffffeab0);
        // Steel window mullion bar.
        rect(wx + 11, wy + 10, 2, 22, 0xff2b3545);
      }
      // Cyan defense capacitor lights beside bunker.
      rect(-34, wy + 12, 6, 20, 0xff4cd4cf);
      rect(-32, wy + 16, 2, 12, 0xffb3fffb);
    }

    // --- 4. Central Fortified Gate of POS MERAPI (Lanes 2–4) ---
    // Ornate Javanese temple-tech gate surround.
    rect(left + 14, 120, 134, 184, 0xff1b2332);
    rect(left + 14, 120, 134, 6, 0xff5a6b82);
    rect(left + 14, 298, 134, 6, 0xff121824);

    // Left & right carved stone gate pillars with gold bands.
    for (final px in [left + 16, -42.0]) {
      rect(px, 126, 16, 172, 0xff3b485c);
      rect(px + 2, 126, 4, 172, 0xff53647d);
      rect(px, 144, 16, 6, 0xffd69b49);
      rect(px, 210, 16, 6, 0xffd69b49);
      rect(px, 274, 16, 6, 0xffd69b49);
    }

    // Recessed heavy blast doors.
    rect(left + 34, 132, 98, 166, 0xff161d29);
    for (var dy = 140.0; dy < 292; dy += 20) {
      rect(left + 38, dy, 90, 14, 0xff222d3f);
      rect(left + 40, dy + 2, 86, 2, 0xff314057);
    }
    // Center blast door seam & glowing cyan energy lock core.
    rect(left + 81, 132, 4, 166, 0xff0f151f);
    rect(left + 68, 198, 30, 32, 0xff2e3c4f);
    rect(left + 72, 202, 22, 24, 0xff152430);
    rect(left + 76, 206, 14, 16, 0xff4fd8d2);
    rect(left + 80, 210, 6, 8, 0xffc7fffb);

    // Glowing lantern torches flanking the gate.
    for (final ly in [156.0, 256.0]) {
      rect(-36, ly, 10, 12, 0xff594230);
      rect(-34, ly + 2, 6, 8, 0xffffbd63);
      rect(-32, ly + 4, 2, 4, 0xfffff1bd);
    }

    // --- 5. "POS MERAPI" Crisp Pixel Signboard above the Gate ---
    rect(left + 12, 90, 138, 24, 0xff131a26);
    rect(left + 12, 90, 138, 2, 0xffffbd63);
    rect(left + 12, 112, 138, 2, 0xffb37d3b);
    rect(left + 12, 90, 2, 24, 0xffffbd63);
    rect(left + 148, 90, 2, 24, 0xffb37d3b);
    _drawPixelText(rect, 'POS MERAPI', left + 22, 96, 2.0, 0xfffaf3df);

    // --- 6. Porch / Defense Barrier Apron directly behind Col 0 (x: -16..0) ---
    rect(-16, 0, 16, heightPx, 0xff2b3646);
    rect(-16, 0, 2, heightPx, 0xff171f2b);
    rect(-2, 0, 2, heightPx, 0xff5a6f82);

    // Fortified bollards / energy emitters at every lane boundary along x = -14..0.
    for (var row = 0; row <= GameConstants.gridRows; row++) {
      final y = (row * cell - 6).clamp(0.0, heightPx - 12.0);
      rect(-14, y, 14, 12, 0xff3f4e63);
      rect(-12, y + 2, 10, 4, 0xff62768f);
      rect(-6, y + 4, 4, 4, 0xff66e8e0);
    }

    // Pixel sandbag defense cover stacks at each lane entrance right behind Si Imut.
    for (var row = 0; row < GameConstants.gridRows; row++) {
      final y = row * cell;
      rect(-14, y + 18, 10, 14, 0xff75654e);
      rect(-12, y + 20, 6, 4, 0xff948163);
      rect(-14, y + 48, 10, 14, 0xff75654e);
      rect(-12, y + 50, 6, 4, 0xff948163);
    }
  }

  /// Minimal 4x5 pixel bitmap font for crisp signboard text without blurry scaling.
  void _drawPixelText(
    void Function(double, double, double, double, int) rect,
    String text,
    double startX,
    double startY,
    double scale,
    int color,
  ) {
    const glyphs = <String, List<String>>{
      'P': ['1110', '1001', '1110', '1000', '1000'],
      'O': ['0110', '1001', '1001', '1001', '0110'],
      'S': ['0111', '1000', '0110', '0001', '1110'],
      'M': ['10001', '11011', '10101', '10001', '10001'],
      'E': ['1111', '1000', '1110', '1000', '1111'],
      'R': ['1110', '1001', '1110', '1010', '1001'],
      'A': ['0110', '1001', '1111', '1001', '1001'],
      'I': ['111', '010', '010', '010', '111'],
      ' ': ['00', '00', '00', '00', '00'],
    };

    var cursorX = startX;
    for (final ch in text.split('')) {
      final rows = glyphs[ch];
      if (rows == null) continue;
      for (var r = 0; r < rows.length; r++) {
        for (var c = 0; c < rows[r].length; c++) {
          if (rows[r][c] == '1') {
            rect(cursorX + c * scale, startY + r * scale, scale, scale, color);
          }
        }
      }
      cursorX += (rows[0].length + 1) * scale;
    }
  }
}
