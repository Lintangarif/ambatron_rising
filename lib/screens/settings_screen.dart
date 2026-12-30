import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/menu/menu_controls.dart';
import '../features/menu/menu_palette.dart';
import '../state/audio_provider.dart';
import '../state/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    void syncMusic() {
      final current = ref.read(settingsProvider);
      ref
          .read(audioServiceProvider)
          .syncBgm(enabled: current.bgmEnabled, volume: current.bgmVolume);
    }

    final compact = MediaQuery.sizeOf(context).height < 420;
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact) const _Heading('Audio'),
        _AudioControl(
          label: 'Efek suara',
          icon: Icons.volume_up_sharp,
          enabled: settings.sfxEnabled,
          volume: settings.sfxVolume,
          onToggle: notifier.toggleSfx,
          onVolume: notifier.setSfxVolume,
          onEnd: (volume) => ref
              .read(audioServiceProvider)
              .playPlaceUnit(
                enabled: ref.read(settingsProvider).sfxEnabled,
                volume: volume,
              ),
        ),
        const SizedBox(height: 8),
        _AudioControl(
          label: 'Musik latar',
          icon: Icons.music_note_sharp,
          enabled: settings.bgmEnabled,
          volume: settings.bgmVolume,
          onToggle: (value) {
            notifier.toggleBgm(value);
            syncMusic();
          },
          onVolume: (value) {
            notifier.setBgmVolume(value);
            syncMusic();
          },
        ),
        if (!compact) ...[
          const SizedBox(height: 24),
          const _Heading('Tampilan'),
        ],
        _Toggle(
          label: 'Tampilkan FPS',
          icon: Icons.speed_sharp,
          enabled: settings.showFps,
          onToggle: notifier.toggleShowFps,
        ),
      ],
    );
    return Scaffold(
      backgroundColor: menuNight,
      appBar: menuAppBar(context, 'Pengaturan'),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 560 && box.maxWidth > box.maxHeight;
            final panel = Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? (box.maxWidth * .045).clamp(20.0, 86.0) : 20,
                vertical: compact ? 8 : 16,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: controls,
              ),
            );
            if (!wide) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: (box.maxHeight - 408).clamp(96.0, 380.0),
                      width: double.infinity,
                      child: const _Outpost(wide: false),
                    ),
                    panel,
                  ],
                ),
              );
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                const _Outpost(wide: true),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: box.maxWidth * .55,
                    child: SingleChildScrollView(child: panel),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Outpost extends StatelessWidget {
  const _Outpost({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage('assets/images/ambatron-outpost.webp'),
          alignment: wide ? Alignment.topRight : const Alignment(.48, -.81),
          fit: BoxFit.cover,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: wide
              ? const LinearGradient(
                  colors: [
                    menuNight,
                    Color(0xf50a101b),
                    Color(0xb30a101b),
                    Color(0x000a101b),
                  ],
                  stops: [0, .32, .5, .68],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000a101b), menuNight],
                  stops: [.62, 1],
                ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: TextStyle(
            fontFamily: pixel,
            fontSize: MediaQuery.sizeOf(context).width >= 1024 ? 30 : 22,
            color: menuAmber,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onToggle,
  });
  final String label;
  final IconData icon;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: enabled,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: menuInk,
          overlayColor: menuAmber,
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(),
        ),
        onPressed: () => onToggle(!enabled),
        child: Row(
          children: [
            Icon(icon, color: enabled ? menuAmber : menuMuted, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 56,
              height: 28,
              padding: const EdgeInsets.all(4),
              color: enabled ? menuAmber : menuBorder,
              alignment: enabled ? Alignment.centerRight : Alignment.centerLeft,
              child: ColoredBox(
                color: enabled ? menuNight : menuMuted,
                child: const SizedBox.square(dimension: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioControl extends StatelessWidget {
  const _AudioControl({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.volume,
    required this.onToggle,
    required this.onVolume,
    this.onEnd,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final double volume;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onVolume;
  final ValueChanged<double>? onEnd;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? menuAmber : menuMuted;
    return Column(
      children: [
        _Toggle(label: label, icon: icon, enabled: enabled, onToggle: onToggle),
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: 'Volume ${label.toLowerCase()}',
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackShape: const RectangularSliderTrackShape(),
                    trackHeight: 8,
                    thumbColor: menuInk,
                    activeTrackColor: color,
                    inactiveTrackColor: menuBorder,
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                    thumbShape: const _PixelThumb(),
                    overlayColor: menuAmber.withValues(alpha: .2),
                    showValueIndicator: ShowValueIndicator.never,
                  ),
                  child: Slider(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    value: volume,
                    divisions: 20,
                    onChanged: onVolume,
                    onChangeEnd: onEnd,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(56),
              child: Text(
                '${(volume * 100).round()}%',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: enabled ? menuInk : menuMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PixelThumb extends SliderComponentShape {
  const _PixelThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(20);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final bounds = Rect.fromCenter(center: center, width: 16, height: 20);
    context.canvas.drawRect(bounds.inflate(2), Paint()..color = menuNight);
    context.canvas.drawRect(bounds, Paint()..color = menuInk);
  }
}
