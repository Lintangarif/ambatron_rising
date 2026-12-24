import 'package:flutter/material.dart';

const menuBackground = Color(0xFF100F0E);
const menuAmber = Color(0xFFFFB657);
const menuInk = Color(0xFFF5EBDE);
const menuMuted = Color(0xFFBEB2A4);
const menuBorder = Color(0xFF3B3026);

class AmbatronMark extends StatelessWidget {
  const AmbatronMark({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _AmbatronMarkPainter()),
      ),
    );
  }
}

class _AmbatronMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 40, size.height / 40);
    final frame = Path()
      ..moveTo(20, 2)
      ..lineTo(37, 11)
      ..lineTo(37, 29)
      ..lineTo(20, 38)
      ..lineTo(3, 29)
      ..lineTo(3, 11)
      ..close();
    canvas.drawPath(frame, Paint()..color = const Color(0xFF241C14));
    canvas.drawPath(
      frame,
      Paint()
        ..color = menuAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final letter = Path()
      ..moveTo(10, 28)
      ..lineTo(20, 11)
      ..lineTo(30, 28)
      ..lineTo(25, 28)
      ..lineTo(20, 19)
      ..lineTo(15, 28)
      ..close();
    canvas.drawPath(letter, Paint()..color = menuAmber);
    canvas.drawRect(
      const Rect.fromLTWH(18, 26, 4, 2),
      Paint()..color = menuAmber,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AmbatronMarkPainter oldDelegate) => false;
}

class MenuBackdrop extends StatelessWidget {
  const MenuBackdrop({super.key, this.alignment = Alignment.center});

  final Alignment alignment;

  static const artwork = AssetImage('assets/images/ambatron-outpost.webp');

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ColoredBox(
        color: const Color(0xFF211A14),
        child: Image(
          image: artwork,
          fit: BoxFit.cover,
          alignment: alignment,
          errorBuilder: (context, error, stack) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.5, -0.5),
                radius: 1.15,
                colors: [Color(0xFF63431F), menuBackground],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
