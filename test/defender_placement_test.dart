import 'package:ambatron_rising/core/enums.dart';
import 'package:ambatron_rising/game/ambatron_game.dart';
import 'package:ambatron_rising/game/components/arena_grid_component.dart';
import 'package:ambatron_rising/game/components/defender_component.dart';
import 'package:ambatron_rising/state/energy_provider.dart';
import 'package:flame/components.dart';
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

  test('Removal mode deletes a defender and refunds its energy once', () {
    final state = ProviderContainer();
    addTearDown(state.dispose);
    final energy = state.read(energyProvider.notifier);
    UnitType? unit = UnitType.siImut;
    var removeMode = false;
    var removedCallbacks = 0;
    final game = AmbatronGame(
      selection: () => unit,
      spend: energy.spendEnergy,
      earn: energy.addEnergy,
      removalMode: () => removeMode,
      onDefenderRemoved: () => removedCallbacks++,
    );

    game.place(0, 0);
    final defender = game.cells[(0, 0)]!;
    expect(state.read(energyProvider), 50);

    removeMode = true;
    unit = null;
    game.place(0, 0);
    expect(game.cells.containsKey((0, 0)), isFalse);
    expect(defender.isAlive, isFalse);
    expect(state.read(energyProvider), 100);
    expect(removedCallbacks, 1);
    expect(game.hint.value, contains('dihapus'));

    // Tapping an empty cell keeps the mode active and changes nothing.
    game.place(0, 0);
    expect(state.read(energyProvider), 100);
    expect(removedCallbacks, 1);
    expect(game.hint.value, 'Tidak ada unit di petak ini.');
    expect(game.removeUnit(4, 8), isFalse);
  });

  test(
    'Arena grid keeps 5x9 coordinates intact with Pos Merapi on the left',
    () {
      expect(ArenaGridComponent.widthPx, 720);
      expect(ArenaGridComponent.heightPx, 400);
      expect(ArenaGridComponent.baseWidth, greaterThan(0));
      expect(
        ArenaGridComponent.sceneWidth,
        greaterThan(ArenaGridComponent.widthPx),
      );
      expect(ArenaGridComponent.cellCenter(0, 0), Vector2(40, 40));
      expect(ArenaGridComponent.cellCenter(4, 8), Vector2(680, 360));
    },
  );
}
