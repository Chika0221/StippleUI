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
  group('halftoneTone', () {
    test('start までは 0', () {
      expect(halftoneTone(0.1, start: 0.35), 0);
      expect(halftoneTone(0.35, start: 0.35), 0);
    });

    test('start の直後はまばら', () {
      final tone = halftoneTone(0.4, start: 0.35);
      expect(tone, greaterThan(0));
      expect(tone, lessThan(0.1));
    });

    test('濃い端で 1', () {
      expect(halftoneTone(1, start: 0.35), 1);
    });

    test('濃い側ほどトーンが上がる', () {
      var last = 0.0;
      for (var t = 0.2; t <= 1.0; t += 0.05) {
        final tone = halftoneTone(t, start: 0.35);
        expect(tone, greaterThanOrEqualTo(last));
        last = tone;
      }
    });
  });

  group('HalftoneCloud', () {
    test('同じ引数なら同じ点群になる', () {
      HalftoneCloud build(int seed) => HalftoneCloud.of(
        size: const Size(120, 40),
        pitch: 2.4,
        seed: seed,
        screen: StHalftoneScreen.stipple,
      );
      expect(build(7).points, build(7).points);
      expect(build(7).points, isNot(build(8).points));
    });

    test('stipple の点同士は pitch 以上離れる', () {
      final cloud = HalftoneCloud.of(
        size: const Size(60, 30),
        pitch: 3,
        seed: 3,
        screen: StHalftoneScreen.stipple,
      );
      final p = cloud.points;
      for (var i = 0; i < cloud.length; i++) {
        for (var j = i + 1; j < cloud.length; j++) {
          final dx = p[i * 2] - p[j * 2];
          final dy = p[i * 2 + 1] - p[j * 2 + 1];
          expect(dx * dx + dy * dy, greaterThanOrEqualTo(9 - 1e-3));
        }
      }
      // 領域をおおむね埋めている。
      expect(cloud.length, greaterThan(60 * 30 / 18));
    });

    test('ノイズは -1〜1 に収まる', () {
      final cloud = HalftoneCloud.of(
        size: const Size(100, 50),
        pitch: 2.4,
        seed: 1,
        screen: StHalftoneScreen.am,
      );
      for (var x = 0.0; x <= 100; x += 7) {
        for (var y = 0.0; y <= 50; y += 7) {
          expect(cloud.noiseAt(x, y), inInclusiveRange(-1, 1));
        }
      }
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

    testWidgets('am の網目でも描ける', (tester) async {
      await tester.pumpWidget(
        _wrap(const StHalftoneFill(screen: StHalftoneScreen.am)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('動きを減らす設定ではすぐに最後のコマを出す', (tester) async {
      await tester.pumpWidget(
        _wrap(const StHalftoneFill(animateIn: true), disableAnimations: true),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
