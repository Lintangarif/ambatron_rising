import 'package:flutter/material.dart';

import '../../characters/character_sprite.dart';
import '../../characters/roster.dart';
import '../../core/constants.dart';
import '../../core/unit_profile.dart';
import 'menu_art.dart';
import 'menu_controls.dart';
import 'menu_palette.dart';

class GuideDialog extends StatelessWidget {
  const GuideDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return _MenuDialog(
      title: 'Cara Bermain',
      characters: const [UnitProfile.pakVinsen, UnitProfile.amba],
      width: 540,
      actions: [
        MenuBackButton(label: 'Tutup', onPressed: () => Navigator.pop(context)),
      ],
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih kartu di atas arena, terus ketuk petak kosong. Angka di sebelah petir itu biaya energinya.',
          ),
          SizedBox(height: 14),
          _DefenderTip(
            UnitProfile.siImut,
            'Taruh di belakang. Tiap ${GameConstants.siImutPeriod} detik, kamu dapat ${GameConstants.siImutEnergy} energi tambahan.',
          ),
          _DefenderTip(
            UnitProfile.masFuad,
            'Pasang di depan buat nahan penyerbu.',
          ),
          _DefenderTip(
            UnitProfile.masFaiz,
            'Pasang di belakang Mas Fuad di jalur yang sama biar leluasa nembak.',
          ),
          SizedBox(height: 12),
          Text(
            'Tahan ${GameConstants.totalWaves} gelombang. Kalau satu aja lolos ke kiri, Pos Merapi jatuh, loh ya!',
            style: TextStyle(color: menuAmber, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _DefenderTip extends StatelessWidget {
  const _DefenderTip(this.profile, this.tip);
  final UnitProfile profile;
  final String tip;

  @override
  Widget build(BuildContext context) {
    final entry = roster.firstWhere((unit) => unit.profile == profile);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          CharacterSprite(entry, size: 66),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    color: entry.color,
                    fontFamily: pixel,
                    fontSize: 15,
                  ),
                ),
                Text(tip),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExitDialog extends StatelessWidget {
  const ExitDialog({super.key, required this.android});
  final bool android;

  @override
  Widget build(BuildContext context) {
    return _MenuDialog(
      title: 'Udah mau cabut?',
      characters: const [UnitProfile.siImut],
      width: 440,
      actions: [
        MenuBackButton(
          label: android ? 'Batal' : 'Kembali',
          onPressed: () => Navigator.pop(context, false),
        ),
        if (android)
          MenuAction(
            label: 'Keluar',
            icon: MenuIcon.exit,
            onTap: () => Navigator.pop(context, true),
          ),
      ],
      child: Text(
        android
            ? 'Si Imut baru pemanasan, loh ya! Yakin mau keluar dari game?'
            : 'Si Imut baru pemanasan, loh ya! Kalau mau keluar, tinggal tutup tab ini.',
      ),
    );
  }
}

class _MenuDialog extends StatelessWidget {
  const _MenuDialog({
    required this.title,
    required this.characters,
    required this.width,
    required this.actions,
    required this.child,
  });

  final String title;
  final List<UnitProfile> characters;
  final double width;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 480 || screen.height < 480;
    final inset = compact ? 14.0 : 24.0;
    return Dialog(
      backgroundColor: menuNight,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ColoredBox(color: menuAmber, child: SizedBox(height: 3)),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      height: compact ? 82 : 118,

                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            'assets/images/arena/pos-merapi.webp',
                          ),
                          fit: BoxFit.cover,
                          alignment: Alignment(0, -.42),
                        ),
                      ),
                      child: Container(
                        padding: EdgeInsets.only(left: inset, right: 8),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              menuNight,
                              Color(0xe60a101b),
                              Color(0x180a101b),
                            ],
                            stops: [0, .43, .87],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      fontFamily: pixel,
                                      fontSize: 28,
                                      color: menuInk,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (final profile in characters)
                              CharacterSprite(
                                roster.firstWhere((e) => e.profile == profile),
                                size: compact ? 60 : 90,
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(inset, 16, inset, 12),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: compact ? 14 : 16,
                          height: 1.35,
                          color: menuInk,
                        ),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: menuBorder),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: inset, vertical: 6),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
