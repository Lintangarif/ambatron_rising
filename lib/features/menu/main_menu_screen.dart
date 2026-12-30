import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/audio_service.dart';
import '../../state/audio_provider.dart';
import '../../state/settings_provider.dart';
import 'menu_art.dart';
import 'menu_controls.dart';
import 'menu_dialogs.dart';
import 'menu_palette.dart';
import 'roster_poster.dart';
import 'unit_archive_screen.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});
  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    ref
        .read(audioServiceProvider)
        .playBgm(
          AudioTrack.menu,
          enabled: settings.bgmEnabled,
          volume: settings.bgmVolume,
        );
  }

  Future<void> exitMenu() async {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final exit = await showDialog<bool>(
      context: context,
      builder: (_) => ExitDialog(android: android),
    );
    if (exit == true && mounted) await SystemNavigator.pop();
  }

  void _openGuide() {
    showDialog<void>(context: context, builder: (_) => const GuideDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: menuNight,
      body: LayoutBuilder(
        builder: (context, box) {
          final wide =
              box.maxWidth >= 540 && box.maxWidth >= box.maxHeight * 1.12;
          final short = box.maxHeight < 500;
          final posterWidth = wide
              ? math.min(box.maxWidth * .75, box.maxHeight * 1.5)
              : math.min(box.maxWidth, 780.0);
          final columnWidth = wide
              ? (box.maxWidth * .37).clamp(224.0, 600.0)
              : box.maxWidth;
          final logoWidth = math.min(
            columnWidth * .89,
            wide ? box.maxHeight * (short ? .55 : .65) : 380.0,
          );
          final controls = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GameLogo(width: logoWidth),
              SizedBox(
                height: short ? 8 : (box.maxHeight * .045).clamp(14.0, 42.0),
              ),
              SizedBox(
                width: (logoWidth * .76).clamp(
                  box.maxHeight >= 720 ? 248.0 : 200.0,
                  320.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MenuAction(
                      label: 'Mulai',
                      icon: MenuIcon.play,
                      onTap: () => Navigator.pushNamed(context, '/levels'),
                    ),
                    SizedBox(height: short ? 4 : 12),
                    MenuAction(
                      label: 'Cara Bermain',
                      icon: MenuIcon.guide,
                      onTap: _openGuide,
                    ),
                    MenuAction(
                      label: 'Arsip Unit',
                      icon: MenuIcon.units,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const UnitArchiveScreen(),
                        ),
                      ),
                    ),
                    MenuAction(
                      label: 'Pengaturan',
                      icon: MenuIcon.settings,
                      onTap: () => Navigator.pushNamed(context, '/settings'),
                    ),
                    MenuAction(
                      label: 'Keluar',
                      icon: MenuIcon.exit,
                      onTap: exitMenu,
                    ),
                  ],
                ),
              ),
            ],
          );

          final poster = _Poster(width: posterWidth, wide: wide);
          if (!wide) {
            return SingleChildScrollView(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  poster,
                  SafeArea(
                    minimum: EdgeInsets.only(
                      top: posterWidth * .56,
                      bottom: 12,
                    ),
                    child: SizedBox(width: columnWidth, child: controls),
                  ),
                ],
              ),
            );
          }
          return Center(
            child: SizedBox(
              width: math.min(box.maxWidth, posterWidth + columnWidth * .68),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Align(alignment: Alignment.centerRight, child: poster),
                  SizedBox(
                    width: columnWidth,
                    child: SafeArea(
                      right: false,
                      minimum: const EdgeInsets.symmetric(vertical: 6),
                      child: SingleChildScrollView(child: controls),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.width, required this.wide});
  final double width;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Stack(
        children: [
          const RosterPoster(),
          if (wide)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [menuNight, Color(0x990a101b), Color(0x000a101b)],
                    stops: [0, .095, .24],
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    if (wide) menuNight,
                    if (wide) const Color(0x000a101b),
                    const Color(0x000a101b),
                    menuNight,
                  ],
                  stops: [
                    if (wide) ...[0, .09],
                    wide ? .84 : .73,
                    1,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
