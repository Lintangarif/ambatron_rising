import 'package:ambatron_rising/game/components/amba_walk_component.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final armor in AmbaArmor.values) {
    testWidgets('Flame loads and loops the ${armor.name} sprite', (
      tester,
    ) async {
      final sprite = AmbaWalkComponent(armor: armor);
      await tester.runAsync(sprite.onLoad);

      final frames = sprite.animation!.frames;
      expect(frames, hasLength(4));
      expect(sprite.size.x, 64);
      for (final (index, frame) in frames.indexed) {
        expect(frame.sprite.srcSize.x, 192);
        expect(frame.sprite.srcSize.y, 192);
        expect(frame.sprite.srcPosition.x, index * 192);
        expect(frame.sprite.srcPosition.y, 0);
      }

      final ticker = sprite.animationTicker!;
      expect(ticker.currentIndex, 0);
      sprite.update(0.16);
      expect(ticker.currentIndex, 1);
      sprite.update(0.45);
      expect(ticker.currentIndex, 0);
    });
  }
}
