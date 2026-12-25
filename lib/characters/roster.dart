import '../core/unit_profile.dart';

import 'package:flutter/material.dart';

import '../game/components/amba_walk_component.dart';

class RosterEntry {
  const RosterEntry(
    this.name,
    this.role,
    this.path,
    this.pose,
    this.color,
    this.profile,
  );
  final UnitProfile profile;
  final String name, role, path;
  final int pose;
  final Color color;
}

final roster = [
  const RosterEntry(
    'Si Imut',
    'Pemasok energi',
    'si_imut/idle.png',
    2,
    Color(0xffedc573),
    UnitProfile.siImut,
  ),
  const RosterEntry(
    'Mas Fuad',
    'Penghadang',
    'mas_fuad/guard.png',
    2,
    Color(0xffa8bf85),
    UnitProfile.masFuad,
  ),
  const RosterEntry(
    'Mas Faiz',
    'Penembak',
    'mas_faiz/shoot.png',
    1,
    Color(0xff77dce2),
    UnitProfile.masFaiz,
  ),
  RosterEntry(
    'Amba-Droid V1',
    'Penyerbu standar',
    'amba/${AmbaArmor.standard.spriteSheet}',
    0,
    const Color(0xff9bbdff),
    UnitProfile.amba,
  ),
  RosterEntry(
    'Amba Helm Merah',
    'Penyerbu · Helm neon',
    'amba/${AmbaArmor.redHelmet.spriteSheet}',
    0,
    const Color(0xffef9b99),
    UnitProfile.amba,
  ),
  RosterEntry(
    'Amba Heavy Hijau',
    'Penyerbu · Armor berat',
    'amba/${AmbaArmor.greenHeavy.spriteSheet}',
    0,
    const Color(0xffb0cd83),
    UnitProfile.amba,
  ),
  const RosterEntry(
    'Pak Vinsen Kurir Gelap',
    'Kurir cepat',
    'pak_vinsen/run.png',
    2,
    Color(0xffb7a3e3),
    UnitProfile.pakVinsen,
  ),
];
