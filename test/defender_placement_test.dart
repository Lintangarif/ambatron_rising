import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/game/ambatron_game.dart';
import 'package:ambatron_rising/game/components/defender_component.dart';
import 'package:ambatron_rising/state/energy_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Only affordable defenders on empty valid cells consume energy', () {
    final state = ProviderContainer();
    addTearDown(state.dispose);
    final energy = state.read(energyProvider.notifier);
    UnitType? unit;
    final game = AmbatronGame(
      selection: () => unit,
      spend: energy.spendEnergy,
      earn: energy.addEnergy,
    );
    game.place(0, 0);
    unit = UnitType.siImut;
    game.place(-1, 0);
    game.place(5, 0);
    game.place(0, 9);
    expect(state.read(energyProvider), 100);
    game.place(0, 0);
    game.place(0, 0);
    expect(state.read(energyProvider), 50);
    unit = UnitType.masFuad;
    game.place(0, 1);
    expect(game.cells.length, 1);
    expect(state.read(energyProvider), 50);
    energy.addEnergy(25);
    game.place(4, 8);
    expect(game.cells[(4, 8)], isA<MasFuadComponent>());
    expect(state.read(energyProvider), 0);
  });
}
