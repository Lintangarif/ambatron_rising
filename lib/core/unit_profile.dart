import 'constants.dart';
import 'enums.dart';

enum UnitProfile {
  siImut(
    100,
    'Menghasilkan ${GameConstants.siImutEnergy} energi tiap ${GameConstants.siImutPeriod} detik untuk menempatkan pembela lain.',
    unit: UnitType.siImut,
  ),
  masFuad(
    300,
    'Menahan penyerbu agar pembela di belakangnya punya waktu.',
    unit: UnitType.masFuad,
  ),
  masFaiz(
    120,
    'Menembakkan proyektil ke arah musuh di jalurnya.',
    unit: UnitType.masFaiz,
    damage: GameConstants.masFaizDamage,
  ),
  amba(
    100,
    'Maju dari kanan menuju markas. Ketiga varian armor memakai statistik yang sama.',
    speed: 35,
    damage: 15,
  ),
  pakVinsen(
    60,
    'Berlari ke arah markas. Ia lebih cepat dari Amba, tetapi memiliki HP lebih rendah.',
    speed: 75,
    damage: 12,
  );

  const UnitProfile(
    this.hp,
    this.description, {
    this.unit,
    this.speed = 0,
    this.damage = 0,
  });
  final double hp, speed, damage;
  final String description;
  final UnitType? unit;
  String get faction => unit == null ? 'Penyerbu' : 'Pembela';
}
