import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';

import '../../core/constants.dart';

class ArenaGridComponent extends PositionComponent with TapCallbacks {
  static const skylineHeight = 190.0;
  static const sceneHeight = heightPx + skylineHeight;
  static const cell = 80.0;
  static const widthPx = cell * GameConstants.gridCols;
  static const heightPx = cell * GameConstants.gridRows;
  final void Function(int row, int column) place;
  ArenaGridComponent(this.place) : super(size: Vector2(widthPx, heightPx));
  static Vector2 cellCenter(int row, int column) =>
      Vector2((column + .5) * cell, (row + .5) * cell);

  @override
  void onTapDown(TapDownEvent event) {
    final p = event.localPosition;
    place((p.y / cell).floor(), (p.x / cell).floor());
  }

  late Image landscape;
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    landscape = await Flame.images.load('arena/pos-merapi.webp');
  }

  late final Picture floor = _drawFloor();

  @override
  void render(Canvas canvas) => canvas.drawPicture(floor);

  Picture _drawFloor() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..filterQuality = FilterQuality.low;
    final imageWidth = landscape.width.toDouble();
    final imageHeight = landscape.height.toDouble();
    final horizon = imageHeight * .5;
    canvas.drawImageRect(
      landscape,
      Rect.fromLTWH(0, 0, imageWidth, horizon),
      const Rect.fromLTWH(0, -skylineHeight, widthPx, skylineHeight),
      paint,
    );
    canvas.drawImageRect(
      landscape,
      Rect.fromLTRB(0, horizon, imageWidth, imageHeight),
      const Rect.fromLTWH(0, 0, widthPx, heightPx),
      paint,
    );
    for (var row = 0; row < GameConstants.gridRows; row++) {
      for (var col = 0; col < GameConstants.gridCols; col++) {
        final x = col * cell, y = row * cell;
        paint.color = (row + col).isEven
            ? const Color(0x451e4c59)
            : const Color(0x38202738);
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), paint);
        paint.color = const Color(0x994b8186);
        canvas.drawRect(Rect.fromLTWH(x, y, cell, 1), paint);
        paint.color = const Color(0x7076a3a0);
        canvas.drawRect(Rect.fromLTWH(x, y, 1, cell), paint);
        paint.color = const Color(0x80121b28);
        canvas.drawRect(Rect.fromLTWH(x, y + cell - 2, cell, 2), paint);
        if (col == 8 || col == 0) {
          paint.color = col == 0
              ? const Color(0xff9d813f)
              : const Color(0xff865546);
          final edge = x + (col == 0 ? 0 : cell - 5);
          for (var k = 0; k < 4; k++) {
            canvas.drawRect(Rect.fromLTWH(edge, y + 8 + 16 * k, 5, 9), paint);
          }
        }
        paint.color = const Color(0xff91a997);
        canvas.drawRect(Rect.fromLTWH(x + 5, y + 6, 8, 2), paint);
        canvas.drawRect(Rect.fromLTWH(x + 5, y + 6, 2, 7), paint);
        paint.color = col == 0
            ? const Color(0xffd59c51)
            : const Color(0xff58726a);
        canvas.drawRect(
          Rect.fromLTWH(x + 5, y + cell - 8, col == 0 ? 17 : 4, 2),
          paint,
        );
      }
    }
    return recorder.endRecording();
  }
}
