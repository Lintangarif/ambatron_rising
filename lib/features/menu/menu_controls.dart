import 'package:flutter/material.dart';

import 'menu_art.dart';
import 'menu_palette.dart';

AppBar menuAppBar(BuildContext context, String title) => AppBar(
  toolbarHeight: MediaQuery.sizeOf(context).height < 640 ? 48 : 56,
  automaticallyImplyLeading: false,
  surfaceTintColor: Colors.transparent,
  backgroundColor: menuNight,
  title: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      MenuBackButton(onPressed: () => Navigator.pop(context), label: 'Beranda'),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: pixel,
              color: menuInk,
              fontSize: 21,
            ),
          ),
        ),
      ),
    ],
  ),
);

class MenuBackButton extends StatelessWidget {
  const MenuBackButton({super.key, required this.onPressed, this.label});

  final VoidCallback? onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final compact = label == null;
    final button = TextButton(
      onPressed: onPressed,
      style:
          TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : 12,
              vertical: 8,
            ),
            foregroundColor: menuInk,
            overlayColor: Colors.transparent,
            shape: const RoundedRectangleBorder(),
            textStyle: const TextStyle(fontFamily: pixel, fontSize: 14),
          ).copyWith(
            backgroundBuilder: (context, states, child) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4 : 0,
                vertical: 4,
              ),
              child: CustomPaint(
                painter: PixelButtonFace(
                  secondary: true,
                  highlighted:
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused),
                  pressed: states.contains(WidgetState.pressed),
                ),
                child: child,
              ),
            ),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomPaint(
            size: Size.square(22),
            painter: MenuGlyph(MenuIcon.back, menuAmber),
          ),
          if (label != null) ...[
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label!)),
            ),
          ],
        ],
      ),
    );
    return compact ? Tooltip(message: 'Kembali', child: button) : button;
  }
}

class MenuAction extends StatelessWidget {
  const MenuAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.fontSize,
  });

  final String label;
  final double? fontSize;
  final MenuIcon icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = icon == MenuIcon.play;
    final height = MediaQuery.sizeOf(context).height;
    final large = height >= 720;
    final rowHeight = (height * .077).clamp(48.0, 64.0);
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        alignment: primary ? Alignment.center : Alignment.centerLeft,
        minimumSize: WidgetStatePropertyAll(
          Size(48, primary ? (large ? 64 : 52) : rowHeight),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: large ? 22 : 14, vertical: 6),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        backgroundBuilder: primary
            ? (context, states, child) => CustomPaint(
                painter: PixelButtonFace(
                  highlighted:
                      states.contains(WidgetState.focused) ||
                      states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                ),
                child: child,
              )
            : null,
        overlayColor: WidgetStatePropertyAll(
          primary ? Colors.transparent : menuAmber.withValues(alpha: .13),
        ),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (primary) return menuNight;
          return states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? menuAmber
              : menuInk;
        }),
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: pixel,
            fontSize:
                fontSize ?? (primary ? (large ? 26 : 22) : (large ? 18 : 14)),
            letterSpacing: 0,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size.square(22),
            painter: MenuGlyph(icon, primary ? menuNight : menuAmber),
          ),
          SizedBox(width: primary ? 10 : 16),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}
