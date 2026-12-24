import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';

class EnergyNotifier extends Notifier<int> {
  @override
  int build() => GameConstants.initialEnergy;

  void addEnergy(int amount) {
    state += amount;
  }

  bool spendEnergy(int cost) {
    if (state < cost) return false;
    state -= cost;
    return true;
  }

  void reset() {
    state = GameConstants.initialEnergy;
  }
}

final energyProvider = NotifierProvider<EnergyNotifier, int>(
  EnergyNotifier.new,
);
