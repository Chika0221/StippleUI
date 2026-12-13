import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/src/foundation/halftone.dart';
import 'package:stipple/stipple.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StTheme(
        data: const StThemeData.light(),
        child: Center(child: SizedBox(width: 200, height: 40, child: child)),
      ),
    ),
  );
}

void main() {
  group('halftoneLevel', () {
    test('始まりより手前は 0', () {
      expect(halftoneLevel(0.2, start: 0.35), 0);
      expect(halftoneLevel(0.35, start: 0.35), 0);
    });

    test('端でいちばん濃い', () {
      expect(halftoneLevel(1, start: 0.35), halftoneLevels);
    });

    test('濃い側ほど段階が上がる', () {
      final levels = [
        for (var t = 0.4; t <= 1.0; t += 0.1) halftoneLevel(t, start: 0.35),
      ];
      for (var i = 1; i < levels.length; i++) {
        expect(levels[i], greaterThanOrEqualTo(levels[i - 1]));
      }
    });

    test('progress が 0 なら点を出さない', () {
      expect(halftoneLevel(1, start: 0.35, progress: 0), 0);
    });
  });

  group('StHalftoneFill', () {
    testWidgets('animateIn のときはコマ送りで刷られて止まる', (tester) async {
      await tester.pumpWidget(_wrap(const StHalftoneFill(animateIn: true)));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('printed を false にすると消えていく', (tester) async {
      await tester.pumpWidget(_wrap(const StHalftoneFill()));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(_wrap(const StHalftoneFill(printed: false)));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('動きを減らす設定ではすぐに最後のコマを出す', (tester) async {
      await tester.pumpWidget(
        _wrap(const StHalftoneFill(animateIn: true), disableAnimations: true),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
