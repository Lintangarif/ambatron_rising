class AudioService {
  Future<void> preload() async {}

  void playPlaceUnit({bool enabled = true, double volume = 1.0}) {
    if (!enabled) return;
  }

  void playEnemyDefeated({bool enabled = true, double volume = 1.0}) {
    if (!enabled) return;
  }
}
