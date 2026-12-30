import 'package:flutter/material.dart';

import 'menu_palette.dart';

class GameLogo extends StatelessWidget {
  const GameLogo({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Ambatron Rising',
      child: SizedBox(
        width: width,
        child: const AspectRatio(
          aspectRatio: MenuTitle.aspectRatio,
          child: CustomPaint(painter: MenuTitle()),
        ),
      ),
    );
  }
}

// Draw the lettering on a single pixel grid, including the stepped slant.
class MenuTitle extends CustomPainter {
  const MenuTitle();

  static const aspectRatio = 75 / 24;

  static const _letters = {
    'A': '.#####. ####### ##...## ##...## ####### ####### ##...## ##...## ##...##',
    'M': '##.....## ###...### ####.#### ######### ##.###.## ##..#..## ##.....## ##.....## ##.....##',
    'B': '######. ####### ##...## ##...## ######. ##...## ##...## ####### ######.',
    'T': '###### ###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##.. ..##..',
    'R': '######. ####### ##...## ##...## ####### ######. ##.###. ##..### ##...##',
    'O': '.#####. ####### ##...## ##...## ##...## ##...## ##...## ####### .#####.',
    'N': '##...## ###..## ###..## ####.## ##.#### ##.#### ##..### ##..### ##...##',
    'I': '#### #### .##. .##. .##. .##. .##. #### ####',
    'S': '.###### ####### ##..... ##..... .#####. .....## .....## ####### ######.',
    'G': '.###### ####### ##..... ##..... ##.#### ##...## ##...## ####### .#####.',
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 75, size.height / 24);
    final paint = Paint()..isAntiAlias = false;
    void bar(double x, double y, double width, Color color) {
      canvas.drawRect(Rect.fromLTWH(x, y, width, 1), paint..color = color);
    }

    void line(String word, double left, double top, List<Color> colors) {
      for (final letter in word.split('')) {
        final glyph = _letters[letter]!.split(' ');
        for (var row = 0; row < glyph.length; row++) {
          final x = left + (8 - row) ~/ 4;
          final y = top + row;
          for (var col = 0; col < glyph[row].length; col++) {
            if (glyph[row][col] == '.') continue;
            bar(x + col, y + 1, 1, colors.last);
            final shade = row == 0
                ? 0
                : row < 6
                ? 1
                : 2;
            bar(x + col, y, 1, colors[shade]);
          }
        }
        left += glyph.first.length + 2;
      }
    }

    line('AMBATRON', 1, 1, const [
      Colors.white,
      menuInk,
      Color(0xffded4b7),
      Color(0xff74645c),
    ]);
    line('RISING', 13, 12, const [
      Color(0xffffe49b),
      menuAmber,
      Color(0xffff9038),
      Color(0xffb4431c),
    ]);
    for (var i = 0; i < 3; i++) {
      bar(2 + 2.0 * i, 14 + 2.0 * i, 9 - 2.0 * i, menuAmber);
      bar(64, 14 + 2.0 * i, 9 - 2.0 * i, menuAmber);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MenuTitle oldDelegate) => false;
}

enum MenuIcon {
  back('''
.....#.....
....##.....
...###.....
..###......
.##########
###########
.##########
..###......
...###.....
....##.....
.....#.....'''),
  play('''
..##.......
..###......
..#####....
..######...
..########.
..#########
..########.
..######...
..#####....
..###......
..##.......'''),
  guide('''
...........
.####.####.
#....#....#
#.##.#.##.#
#....#....#
#.##.#.##.#
#....#....#
#....#....#
#####.#####
.....#.....
...........'''),
  units('''
....###....
...#####...
...#####...
.#..###..#.
###.....###
.#..###..#.
...#####...
..#######..
#.#######.#
#.#######.#
...........'''),
  settings('''
....###....
.#..###..#.
.#########.
..#######..
####...####
####...####
####...####
..#######..
.#########.
.#..###..#.
....###....'''),
  exit('''
######.....
##...#.....
##.....#...
##.....##..
##..######.
##..#######
##..######.
##.....##..
##.....#...
##...#.....
######.....''');

  const MenuIcon(this.pixels);
  final String pixels;
}

class MenuGlyph extends CustomPainter {
  const MenuGlyph(this.icon, this.color);
  final MenuIcon icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final unit = size.width / 11;
    final rows = icon.pixels.split('\n');
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '#') {
          canvas.drawRect(Rect.fromLTWH(x * unit, y * unit, unit, unit), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(MenuGlyph oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}

class PixelButtonFace extends CustomPainter {
  const PixelButtonFace({
    required this.highlighted,
    required this.pressed,
    this.secondary = false,
  });
  final bool highlighted;
  final bool pressed;
  final bool secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    void layer(double top, double bottom, Color color) {
      paint.color = color;
      final height = size.height - top - bottom;
      canvas.drawRect(Rect.fromLTWH(4, top, size.width - 8, height), paint);
      canvas.drawRect(Rect.fromLTWH(0, top + 4, size.width, height - 8), paint);
    }

    if (secondary) {
      layer(0, 0, const Color(0xff060b13));
      layer(
        pressed ? 3 : 0,
        pressed ? 0 : 3,
        highlighted || pressed ? menuAmber : const Color(0xff526781),
      );
      layer(
        pressed ? 5 : 2,
        pressed ? 0 : 3,
        highlighted ? menuBorder : const Color(0xff243348),
      );
      return;
    }
    layer(0, 0, const Color(0xffb74f1e));
    layer(pressed ? 4 : 0, pressed ? 0 : 5, const Color(0xffffe7af));
    layer(
      pressed ? 7 : 3,
      pressed ? 0 : 5,
      highlighted ? const Color(0xffffd587) : menuAmber,
    );
  }

  @override
  bool shouldRepaint(PixelButtonFace oldDelegate) =>
      secondary != oldDelegate.secondary ||
      highlighted != oldDelegate.highlighted ||
      pressed != oldDelegate.pressed;
}
