import 'package:ambatron_rising/game/components/defender_component.dart';
import 'package:ambatron_rising/game/components/enemy_component.dart';
import 'package:ambatron_rising/game/components/projectile_component.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Enemy stats, single death callback, and single breach callback', () {
    final amba = AmbaDroidComponent();
    expect(amba.maxHp, 100);
    expect(amba.speed, 35);
    expect(amba.damage, 15);
    expect(amba.size.x, greaterThan(0));
    expect(amba.size.y, greaterThan(0));

    var deaths = 0;
    final vinsen = PakVinsenComponent();
    expect(vinsen.maxHp, 60);
    expect(vinsen.speed, 75);
    expect(vinsen.damage, 12);
    vinsen.onDefeated = (_) => deaths++;

    vinsen.takeDamage(25);
    expect(vinsen.hp, 35);
    expect(deaths, 0);
    vinsen.takeDamage(25);
    expect(vinsen.hp, 10);
    vinsen.takeDamage(25);
    expect(vinsen.hp, 0);
    expect(vinsen.isDead, isTrue);
    expect(deaths, 1);
    vinsen.takeDamage(25);
    expect(deaths, 1);

    var breaches = 0;
    final runner = PakVinsenComponent();
    runner.onBreached = (_) => breaches++;
    runner.position = Vector2(60, 40);
    runner.update(0.01);
    expect(breaches, 0, reason: 'entering column 0 is not a breach yet');
    runner.position = Vector2(10, 40);
    runner.update(1);
    expect(breaches, 1);
    runner.update(1);
    expect(breaches, 1, reason: 'breach fires once per enemy');

    var deadBreaches = 0;
    final dead = PakVinsenComponent();
    dead.onBreached = (_) => deadBreaches++;
    dead.takeDamage(60);
    dead.position = Vector2(10, 40);
    dead.update(1);
    expect(deadBreaches, 0);
  });

  test('Enemy attacks a same-lane defender once per second and resumes', () {
    var defenderDeaths = 0;
    final fuad = MasFuadComponent();
    fuad.onDefeated = (_) => defenderDeaths++;
    fuad.position = Vector2(200, 40);

    final amba = AmbaDroidComponent();
    amba.position = Vector2(190, 40);
    amba.onCollisionStart({}, fuad);
    expect(amba.blockingDefender, same(fuad));

    final heldX = amba.position.x;
    amba.update(0.5);
    expect(fuad.hp, 300);
    expect(amba.position.x, heldX);
    amba.update(0.6);
    expect(fuad.hp, 285);
    expect(amba.position.x, heldX);

    // Cross-lane contact is ignored.
    final crossLane = AmbaDroidComponent()..position = Vector2(190, 120);
    crossLane.onCollisionStart({}, fuad);
    final crossX = crossLane.position.x;
    crossLane.update(0.5);
    expect(crossLane.position.x, lessThan(crossX));
    expect(fuad.hp, 285);

    var guard = 0;
    while (fuad.isAlive && guard < 30) {
      amba.update(1);
      guard++;
    }
    expect(fuad.isAlive, isFalse);
    expect(fuad.hp, 0);
    expect(defenderDeaths, 1);
    expect(amba.blockingDefender, isNull);

    final releasedX = amba.position.x;
    amba.update(0.5);
    expect(amba.position.x, lessThan(releasedX));
  });

  test('Projectile hits one target once and death is handled once', () {
    var deaths = 0;
    final enemy = PakVinsenComponent();
    enemy.onDefeated = (_) => deaths++;
    enemy.position = Vector2(300, 40);

    final first = ProjectileComponent();
    first.onCollisionStart({}, enemy);
    expect(first.spent, isTrue);
    expect(enemy.hp, 35);

    final second = ProjectileComponent();
    second.onCollisionStart({}, enemy);
    expect(second.spent, isTrue);
    expect(enemy.hp, 10);

    first.onCollisionStart({}, enemy);
    expect(enemy.hp, 10, reason: 'spent projectile cannot hit again');

    final third = ProjectileComponent();
    third.onCollisionStart({}, enemy);
    expect(enemy.hp, 0);
    expect(deaths, 1);

    final fourth = ProjectileComponent();
    fourth.onCollisionStart({}, enemy);
    expect(enemy.hp, 0);
    expect(deaths, 1, reason: 'dead enemy ignores extra projectiles');
    expect(fourth.spent, isFalse);
  });
}
