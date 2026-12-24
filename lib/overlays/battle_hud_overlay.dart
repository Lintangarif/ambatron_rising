import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../game/ambatron_game.dart';

class BattleHudOverlay extends ConsumerWidget {
  const BattleHudOverlay({super.key, required this.game});

  final AmbatronGame game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const SizedBox.shrink();
  }
}
