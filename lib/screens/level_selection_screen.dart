import 'package:flutter/material.dart';

import '../features/menu/menu_palette.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: menuBackground,
    appBar: AppBar(
      backgroundColor: menuBackground,
      foregroundColor: menuInk,
      title: const Text('Pilih arena', style: TextStyle(fontFamily: pixel)),
    ),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ColoredBox(
              color: menuPanel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: 2.8,
                    child: Image.asset(
                      'assets/images/ambatron-outpost.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pos Merapi',
                          style: TextStyle(
                            color: menuInk,
                            fontSize: 32,
                            fontFamily: pixel,
                          ),
                        ),
                        const Text(
                          '5 jalur  /  9 kolom',
                          style: TextStyle(
                            color: menuAmber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Bangun pasokan energi di belakang. Tempatkan penembak di tengah dan penghadang di depan.',
                          style: TextStyle(color: menuMuted, fontSize: 16),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: menuAmber,
                            foregroundColor: menuBackground,
                            minimumSize: const Size(180, 48),
                            shape: const RoundedRectangleBorder(),
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/game'),
                          icon: const Icon(Icons.shield_outlined),
                          label: const Text('Masuk arena'),
                        ),
                      ],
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
