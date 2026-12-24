import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/enums.dart';
import '../widgets/menu_style.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  Future<void> _confirmExit(BuildContext context) async {
    final canExit = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF211B16),
        title: const Text('Keluar dari permainan?'),
        content: Text(
          canExit
              ? 'Permainan akan ditutup.'
              : 'Tutup tab browser untuk keluar dari permainan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: menuAmber),
            child: Text(canExit ? 'Batal' : 'Kembali'),
          ),
          if (canExit)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: menuAmber,
                foregroundColor: menuBackground,
              ),
              child: const Text('Keluar'),
            ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: menuAmber,
      scaffoldBackgroundColor: menuBackground,
    );

    return Theme(
      data: darkTheme,
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final desktop = viewport.maxWidth >= 760;
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: desktop ? 36 : 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _MenuHeader(desktop: desktop),
                          const SizedBox(height: 20),
                          _MenuHero(
                            desktop: desktop,
                            onStart: () =>
                                Navigator.pushNamed(context, '/levels'),
                            onSettings: () =>
                                Navigator.pushNamed(context, '/settings'),
                            onExit: () => _confirmExit(context),
                          ),
                          const SizedBox(height: 26),
                          const _CharacterRoster(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: menuBorder)),
      ),
      child: Row(
        children: [
          const AmbatronMark(size: 34),
          const SizedBox(width: 11),
          const Expanded(
            child: Text(
              'AMBATRON RISING',
              style: TextStyle(
                color: menuInk,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
          ),
          if (desktop)
            const Text(
              'PEMAIN TUNGGAL  /  LURING',
              style: TextStyle(
                color: menuMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.7,
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuHero extends StatelessWidget {
  const _MenuHero({
    required this.desktop,
    required this.onStart,
    required this.onSettings,
    required this.onExit,
  });

  final bool desktop;
  final VoidCallback onStart;
  final VoidCallback onSettings;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final compact = !desktop;
    final displayStyle = TextStyle(
      color: menuInk,
      fontSize: compact ? 37 : 58,
      fontWeight: FontWeight.w900,
      height: 0.97,
      letterSpacing: compact ? -1.1 : -2.3,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          Positioned.fill(
            left: desktop ? 335 : 0,
            bottom: compact ? 108 : 0,
            child: MenuBackdrop(
              alignment: compact
                  ? const Alignment(0.37, -1)
                  : Alignment.topCenter,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: desktop
                      ? Alignment.centerLeft
                      : Alignment.bottomCenter,
                  end: desktop ? Alignment.centerRight : Alignment.topCenter,
                  stops: desktop
                      ? const [0, 0.31, 0.55, 1]
                      : const [0, 0.43, 0.73, 1],
                  colors: desktop
                      ? const [
                          Color(0xFF19140F),
                          Color(0xFF19140F),
                          Color(0x7619140F),
                          Color(0x0619140F),
                        ]
                      : const [
                          Color(0xFF19140F),
                          Color(0xFF19140F),
                          Color(0x6819140F),
                          Color(0x0319140F),
                        ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: menuBorder),
                ),
              ),
            ),
          ),
          Padding(
            padding: desktop
                ? const EdgeInsets.fromLTRB(36, 31, 24, 32)
                : const EdgeInsets.fromLTRB(20, 169, 20, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LANE TOWER DEFENSE',
                    style: TextStyle(
                      color: menuAmber,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text.rich(
                      TextSpan(
                        text: 'AMBATRON\n',
                        children: [
                          TextSpan(
                            text: 'RISING',
                            style: displayStyle.copyWith(color: menuAmber),
                          ),
                        ],
                      ),
                      style: displayStyle,
                      semanticsLabel: 'Ambatron Rising',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Tempatkan unit di lima jalur dan tahan tiga gelombang musuh.',
                    style: TextStyle(
                      color: menuMuted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 23),
                  LayoutBuilder(
                    builder: (context, box) => SizedBox(
                      width: desktop ? 297 : box.maxWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: onStart,
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 22,
                            ),
                            label: const Text('Mulai'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 50),
                              backgroundColor: menuAmber,
                              foregroundColor: const Color(0xFF231508),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _SecondaryAction(
                                icon: Icons.settings_outlined,
                                label: 'Pengaturan',
                                onPressed: onSettings,
                              ),
                              _SecondaryAction(
                                icon: Icons.logout_rounded,
                                label: 'Keluar',
                                onPressed: onExit,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        foregroundColor: menuInk,
        backgroundColor: const Color(0xDD241C15),
        side: const BorderSide(color: Color(0xFF66503A)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CharacterRoster extends StatelessWidget {
  const _CharacterRoster();

  static final characters = [
    (
      name: UnitType.siImut.label,
      role: 'Pemasok energi',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEAC471),
    ),
    (
      name: UnitType.masFuad.label,
      role: 'Penghadang',
      icon: Icons.shield_outlined,
      color: Color(0xFF91B7DF),
    ),
    (
      name: UnitType.masFaiz.label,
      role: 'Penembak',
      icon: Icons.my_location,
      color: Color(0xFF85CBB1),
    ),
    (
      name: EnemyType.ambaDroidV1.label,
      role: 'Musuh standar',
      icon: Icons.smart_toy_outlined,
      color: Color(0xFFE5A183),
    ),
    (
      name: EnemyType.pakVinsen.label,
      role: 'Musuh cepat',
      icon: Icons.flash_on_rounded,
      color: Color(0xFFE59897),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text(
            'Pembela dan musuh',
            style: TextStyle(
              color: menuInk,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.35,
            ),
          ),
        ),
        const SizedBox(height: 11),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = switch (constraints.maxWidth) {
              >= 870 => 5,
              >= 570 => 3,
              >= 305 => 2,
              _ => 1,
            };
            const spacing = 10.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final character in characters)
                  SizedBox(
                    width: width,
                    child: _CharacterCard(
                      name: character.name,
                      role: character.role,
                      icon: character.icon,
                      accent: character.color,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.name,
    required this.role,
    required this.icon,
    required this.accent,
  });

  final String name;
  final String role;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        border: Border.all(color: menuBorder),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF191613),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            style: const TextStyle(
              color: menuInk,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(role, style: const TextStyle(color: menuMuted, fontSize: 11)),
        ],
      ),
    );
  }
}
