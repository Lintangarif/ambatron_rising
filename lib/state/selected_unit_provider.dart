import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/enums.dart';

class SelectedUnitNotifier extends Notifier<UnitType?> {
  @override
  UnitType? build() => null;

  void select(UnitType? unit) {
    state = unit;
  }

  void clear() {
    state = null;
  }
}

final selectedUnitProvider = NotifierProvider<SelectedUnitNotifier, UnitType?>(
  SelectedUnitNotifier.new,
);
