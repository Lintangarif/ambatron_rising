import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import 'menu_palette.dart';
import 'roster_poster.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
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
                  'Pimpin pasukan pembela. Jaga lima jalur dari tiga gelombang penyerbu.',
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
                      if (wide)
                        Row(
                          children: [
                            Expanded(flex: 1, child: controls),
                            const SizedBox(width: 30),
                            const Expanded(flex: 2, child: RosterPoster()),
                          ],
                        )
                      else ...[
                        const RosterPoster(),
                        const SizedBox(height: 16),
                        controls,
                      ],
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Semantics(
                            header: true,
                            child: const Text(
                              'Arsip unit',
                              style: TextStyle(
                                fontFamily: pixel,
                                fontSize: 22,
                                color: menuInk,
                              ),
                            ),
                          ),
                          const Text(
                            'Ketuk unit untuk melihat statistik',
                            style: TextStyle(color: menuMuted),
                          ),
                        ],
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
                                    onTap: () => showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          _UnitDossier(entry: roster[i]),
                                    ),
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
  const _CharacterCard({required this.entry, required this.onTap});
  final RosterEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Statistik ${entry.name}, ${entry.profile.faction}',
      child: Material(
        color: menuPanel,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: menuBorder, width: 1),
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
                    entry.profile.faction,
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

class _UnitDossier extends StatelessWidget {
  const _UnitDossier({required this.entry});
  final RosterEntry entry;

  @override
  Widget build(BuildContext context) {
    final profile = entry.profile;
    final stats = {
      'Daya tahan': '${profile.hp.toInt()} HP',
      if (profile.unit != null)
        'Biaya penempatan': '${profile.unit!.cost} energi',
      if (profile.unit == null) ...{
        'Serangan': '${profile.damage.toInt()}',
        'Kecepatan': '${profile.speed.toInt()} unit/dtk',
      },
    };
    return AlertDialog(
      scrollable: true,
      backgroundColor: menuPanel,
      shape: const RoundedRectangleBorder(side: BorderSide(color: menuBorder)),
      title: Text(
        entry.name,
        style: const TextStyle(fontFamily: pixel, color: menuInk, fontSize: 22),
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ColoredBox(
              color: menuBackground,
              child: Center(
                child: CharacterSprite(entry, size: 136, animate: true),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${profile.faction}  /  ${entry.role}',
              style: TextStyle(color: entry.color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(profile.description, style: const TextStyle(color: menuInk)),
            const SizedBox(height: 12),
            for (final stat in stats.entries) ...[
              const Divider(color: menuBorder),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(stat.key, style: const TextStyle(color: menuMuted)),
                  Text(
                    stat.value,
                    style: const TextStyle(
                      color: menuInk,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup', style: TextStyle(color: menuAmber)),
        ),
      ],
    );
  }
}
