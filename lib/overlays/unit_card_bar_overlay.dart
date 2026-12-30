import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../characters/character_sprite.dart';
import '../characters/roster.dart';
import '../core/enums.dart';
import '../features/menu/menu_palette.dart';
import '../game/ambatron_game.dart';
import '../state/energy_provider.dart';
import '../state/game_status_provider.dart';
import '../state/remove_mode_provider.dart';
import '../state/selected_unit_provider.dart';

class UnitCardBarOverlay extends ConsumerWidget {
  const UnitCardBarOverlay({super.key, required this.game});
  final AmbatronGame game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedUnitProvider);
    final removeMode = ref.watch(removeModeProvider);
    final playing = ref.watch(gameStatusProvider) == GameStatus.playing;
    final energy = ref.watch(energyProvider);
    final defenders = roster.where((entry) => entry.profile.unit != null);

    void pick(UnitType unit) {
      ref.read(removeModeProvider.notifier).disable();
      if (selected == unit || energy < unit.cost) {
        ref.read(selectedUnitProvider.notifier).clear();
        game.hint.value = energy < unit.cost
            ? 'Energi belum cukup untuk ${unit.label}.'
            : 'Pilih kartu pembela, lalu ketuk petak kosong.';
        return;
      }
      ref.read(selectedUnitProvider.notifier).select(unit);
      game.hint.value = 'Tempatkan ${unit.label} di petak kosong.';
    }

    void toggleRemove() {
      if (removeMode) {
        ref.read(removeModeProvider.notifier).disable();
        game.hint.value = 'Pilih kartu pembela, lalu ketuk petak kosong.';
        return;
      }
      ref.read(removeModeProvider.notifier).enable();
      ref.read(selectedUnitProvider.notifier).clear();
      game.hint.value = 'Mode hapus: ketuk pembela di petak untuk menghapus (energi kembali).';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        Expanded(child: _Energy(energy)),
        for (final entry in defenders)
          Expanded(
            child: _Card(
              entry: entry,
              selected: entry.profile.unit == selected && !removeMode,
              affordable: energy >= entry.profile.unit!.cost,
              onTap: playing ? () => pick(entry.profile.unit!) : null,
            ),
          ),
        Expanded(
          child: _RemoveTool(
            active: removeMode,
            onTap: playing ? toggleRemove : null,
          ),
        ),
      ],
    );
  }
}

class _Energy extends StatelessWidget {
  const _Energy(this.amount);
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$amount energi',
      excludeSemantics: true,
      child: ColoredBox(
        color: menuNight,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
          child: Column(
            children: [
              const Expanded(
                flex: 5,
                child: FittedBox(
                  child: Icon(Icons.bolt_sharp, size: 52, color: menuAmber),
                ),
              ),
              Expanded(
                flex: 3,
                child: FittedBox(
                  child: Text(
                    '$amount',
                    style: const TextStyle(
                      fontFamily: pixel,
                      color: menuInk,
                      fontSize: 24,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Energi',
                    style: TextStyle(
                      color: menuAmber,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemoveTool extends StatelessWidget {
  const _RemoveTool({required this.active, required this.onTap});
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = active && onTap != null;
    const accent = Color(0xffff8b6b);
    return Semantics(
      button: true,
      selected: enabled,
      label: enabled ? 'Hapus unit aktif' : 'Hapus unit',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Hapus unit',
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: enabled
                ? const Color(0xff5a241e)
                : Color.lerp(menuNight, accent, onTap == null ? .05 : .16),
            foregroundColor: accent,
            side: BorderSide(
              color: enabled
                  ? menuAmber
                  : accent.withValues(alpha: onTap == null ? .25 : .7),
              width: enabled ? 3 : 1,
            ),
            shape: const RoundedRectangleBorder(),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onTap,
          child: Opacity(
            opacity: onTap == null && !enabled ? .52 : 1,
            child: LayoutBuilder(
              builder: (context, box) {
                final short = box.maxHeight < 86;
                final caption = short ? 14.0 : 19.0;
                return Padding(
                  padding: const EdgeInsets.all(3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: caption,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Hapus',
                            style: TextStyle(
                              color: enabled ? menuAmber : menuInk,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Icon(
                              Icons.delete_outline_sharp,
                              size: 48,
                              color: enabled ? menuAmber : accent,
                            ),
                          ),
                        ),
                      ),
                      ColoredBox(
                        color: enabled ? menuAmber : menuNight,
                        child: SizedBox(
                          height: caption + 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Text(
                                enabled ? 'Ketuk unit' : 'Alat',
                                style: TextStyle(
                                  color: enabled ? menuNight : accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _Card extends StatelessWidget {
  const _Card({
    required this.entry,
    required this.selected,
    required this.affordable,
    required this.onTap,
  });
  final RosterEntry entry;
  final bool selected, affordable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cost = entry.profile.unit!.cost;
    final active = affordable && onTap != null;
    final border = selected
        ? menuAmber
        : active
        ? entry.color
        : menuBorder;
    return Semantics(
      selected: selected,
      label:
          '${entry.name}, $cost energi${affordable ? "" : ", energi belum cukup"}',
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: selected
              ? const Color(0xff61431e)
              : Color.lerp(menuNight, entry.color, active ? .24 : .08),
          foregroundColor: menuAmber,
          side: BorderSide(color: border, width: selected ? 3 : 1),
          shape: const RoundedRectangleBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onTap,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: active ? 1 : .52,
            child: LayoutBuilder(
              builder: (context, box) {
                final short = box.maxHeight < 86;
                final caption = short ? 14.0 : 19.0;
                return Padding(
                  padding: const EdgeInsets.all(3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: caption,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            entry.name,
                            style: const TextStyle(
                              color: menuInk,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: 0,
                            maxWidth: double.infinity,
                            maxHeight: double.infinity,
                            child: CharacterSprite(
                              entry,
                              size: (box.maxHeight - caption * 2) * 1.75,
                            ),
                          ),
                        ),
                      ),
                      ColoredBox(
                        color: selected ? menuAmber : menuNight,
                        child: SizedBox(
                          height: caption + 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bolt_sharp,
                                  size: 18,
                                  color: selected ? menuNight : menuAmber,
                                ),
                                Text(
                                  '$cost',
                                  style: TextStyle(
                                    fontFamily: pixel,
                                    fontSize: 15,
                                    height: 1,
                                    color: selected ? menuNight : menuInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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
