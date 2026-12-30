class GameConstants {
  GameConstants._();

  static const int gridRows = 5;
  static const int gridCols = 9;
  static const int totalWaves = 3;

  static const int initialEnergy = 100;
  static const int siImutCost = 50;
  static const int masFuadCost = 75;
  static const int masFaizCost = 100;
  static const int siImutEnergy = 25;
  static const int siImutPeriod = 4;
  static const double masFaizDamage = 25;

  static const String battleHudOverlayId = 'battle_hud';
  static const String unitCardBarOverlayId = 'unit_card_bar';
  static const String pauseOverlayId = 'pause';
  static const String gameOverOverlayId = 'game_over';
  static const String resultOverlayId = 'result';
}
