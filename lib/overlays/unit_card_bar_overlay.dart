import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/ambatron_game.dart';
import '../features/menu/menu_palette.dart';
import '../characters/roster.dart';
import '../characters/character_sprite.dart';
import '../state/selected_unit_provider.dart';

class UnitCardBarOverlay extends ConsumerWidget {
  const UnitCardBarOverlay({super.key, required this.game});
  final AmbatronGame game;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedUnitProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in roster.where((e) => e.profile.unit != null))
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: selected == entry.profile.unit
                      ? const Color(0xff463b2a)
                      : menuPanel,
                  side: BorderSide(
                    color: selected == entry.profile.unit
                        ? menuAmber
                        : menuBorder,
                  ),
                  shape: const RoundedRectangleBorder(),
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 2,
                  ),
                ),
                onPressed: () {
                  ref
                      .read(selectedUnitProvider.notifier)
                      .select(entry.profile.unit);
                  game.hint.value = 'Tempatkan ${entry.name} di petak kosong.';
                },
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    CharacterSprite(entry, size: 44),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          entry.name,
                          style: const TextStyle(
                            color: menuInk,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${entry.profile.unit!.cost} energi',
                          style: const TextStyle(color: menuAmber),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
