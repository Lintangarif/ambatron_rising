import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemoveModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void enable() => state = true;

  void disable() => state = false;

  void toggle() => state = !state;
}

final removeModeProvider = NotifierProvider<RemoveModeNotifier, bool>(
  RemoveModeNotifier.new,
);
