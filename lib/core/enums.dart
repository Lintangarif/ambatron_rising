import 'constants.dart';

enum UnitType {
  siImut(label: 'Si Imut', cost: GameConstants.siImutCost),
  masFuad(label: 'Mas Fuad', cost: GameConstants.masFuadCost),
  masFaiz(label: 'Mas Faiz', cost: GameConstants.masFaizCost);

  const UnitType({required this.label, required this.cost});

  final String label;
  final int cost;
}

enum EnemyType {
  ambaDroidV1(label: 'Amba-Droid V1'),
  pakVinsen(label: 'Pak Vinsen Kurir Gelap');

  const EnemyType({required this.label});

  final String label;
}

enum GameStatus {
  menu,
  playing,
  paused,
  won,
  lost,
}
