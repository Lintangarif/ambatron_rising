import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import 'menu_palette.dart';
import 'outpost_sky.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int selected = 3;
  final stageKey = GlobalKey();

  Future<void> exitMenu() async {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: menuPanel,
        shape: const RoundedRectangleBorder(),
        title: const Text(
          'Keluar dari permainan?',
          style: TextStyle(color: menuInk),
        ),
        content: Text(
          android
              ? 'Permainan akan ditutup.'
              : 'Tutup tab browser untuk keluar dari permainan.',
          style: const TextStyle(color: menuMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              android ? 'Batal' : 'Kembali',
              style: const TextStyle(color: menuAmber),
            ),
          ),
          if (android)
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar', style: TextStyle(color: menuAmber)),
            ),
        ],
      ),
    );
    if (exit == true && mounted) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final entry = roster[selected];
    return Scaffold(
      backgroundColor: menuBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 800;
            final narrow = bounds.maxWidth < 560;
            final actionStyle = TextButton.styleFrom(
              foregroundColor: menuInk,
              minimumSize: const Size(48, 48),
              shape: const RoundedRectangleBorder(),
            );
            final controls = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  label: 'Ambatron Rising',
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        text: 'AMBATRON\n',
                        children: [
                          const TextSpan(
                            text: 'RISING',
                            style: TextStyle(color: menuAmber),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: pixel,
                        fontSize: wide ? 58 : 42,
                        height: 1.0,
                        color: menuInk,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pertahankan lima jalur dari tiga gelombang musuh.',
                  style: TextStyle(color: menuMuted, fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: menuAmber,
                    foregroundColor: menuBackground,
                    minimumSize: const Size(180, 50),
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/levels'),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Mulai',
                    style: TextStyle(fontFamily: pixel, fontSize: 17),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      style: actionStyle,
                      onPressed: () =>
                          Navigator.pushNamed(context, '/settings'),
                      icon: const Icon(Icons.tune, size: 17),
                      label: const Text('Pengaturan'),
                    ),
                    TextButton.icon(
                      style: actionStyle,
                      onPressed: exitMenu,
                      icon: const Icon(Icons.logout, size: 17),
                      label: const Text('Keluar'),
                    ),
                  ],
                ),
              ],
            );
            final stage = Column(
              key: stageKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: wide
                      ? 258
                      : narrow
                      ? 172
                      : 228,
                  child: CustomPaint(
                    painter: const OutpostSky(),
                    child: Align(
                      alignment: const Alignment(0, .6),
                      child: CharacterSprite(
                        entry,
                        size: wide
                            ? 245
                            : narrow
                            ? 164
                            : 210,
                        animate: true,
                      ),
                    ),
                  ),
                ),
                ColoredBox(
                  color: menuPanel,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          entry.name,
                          style: const TextStyle(
                            color: menuInk,
                            fontFamily: pixel,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          entry.role,
                          style: const TextStyle(
                            color: menuMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 16 : 32,
                vertical: narrow ? 14 : 26,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Menu utama',
                        style: TextStyle(
                          fontFamily: pixel,
                          color: menuMuted,
                          fontSize: 16,
                        ),
                      ),
                      const Divider(color: menuBorder, height: 20),
                      if (wide)
                        Row(
                          children: [
                            Expanded(flex: 4, child: controls),
                            const SizedBox(width: 30),
                            Expanded(flex: 5, child: stage),
                          ],
                        )
                      else ...[
                        controls,
                        const SizedBox(height: 10),
                        stage,
                      ],
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Pilih karakter',
                          style: TextStyle(
                            fontFamily: pixel,
                            fontSize: 22,
                            color: menuInk,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, box) {
                          final cols = box.maxWidth >= 1030
                              ? 7
                              : box.maxWidth >= 700
                              ? 4
                              : box.maxWidth >= 465
                              ? 3
                              : 2;
                          const gap = 8.0;
                          final w = (box.maxWidth - gap * (cols - 1)) / cols;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (var i = 0; i < roster.length; i++)
                                SizedBox(
                                  width: w,
                                  child: _CharacterCard(
                                    entry: roster[i],
                                    selected: i == selected,
                                    faction: i < 3 ? 'Pembela' : 'Musuh',
                                    onTap: () {
                                      setState(() => selected = i);
                                      if (!wide &&
                                          stageKey.currentContext != null) {
                                        Scrollable.ensureVisible(
                                          stageKey.currentContext!,
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 240,
                                                ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.entry,
    required this.faction,
    required this.selected,
    required this.onTap,
  });
  final RosterEntry entry;
  final String faction;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${entry.name}, $faction',
      child: Material(
        color: selected ? const Color(0xff263143) : menuPanel,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected ? menuAmber : menuBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          focusColor: menuAmber.withValues(alpha: .28),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    faction,
                    style: const TextStyle(color: menuMuted, fontSize: 12),
                  ),
                  Center(child: CharacterSprite(entry, size: 96)),
                  const SizedBox(height: 6),
                  Text(
                    entry.name,
                    style: const TextStyle(
                      color: menuInk,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
