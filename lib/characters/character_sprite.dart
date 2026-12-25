import 'dart:async';

import 'package:flutter/material.dart';

import 'roster.dart';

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
