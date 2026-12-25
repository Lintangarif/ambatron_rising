import 'package:flutter/material.dart';

class RosterPoster extends StatelessWidget {
  const RosterPoster({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 2,
      child: Image.asset(
        'assets/images/menu/roster-poster.webp',
        fit: BoxFit.contain,
        semanticLabel:
            'Poster tujuh karakter Ambatron Rising, dengan Si Imut di depan '
            'dan Amba-Droid V1 di belakang.',
      ),
    );
  }
}
