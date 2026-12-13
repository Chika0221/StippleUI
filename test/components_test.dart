import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/stipple.dart';

Widget _wrap(
  Widget child, {
  StThemeData theme = const StThemeData.light(),
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StTheme(
        data: theme,
        child: Center(child: child),
      ),
    ),
  );
}

void main() {
  group('StButton', () {
    testWidgets('押すと onPressed を呼ぶ', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _wrap(StButton(onPressed: () => count++, child: const Text('GO'))),
      );
      await tester.tap(find.text('GO'));
      expect(count, 1);
    });

    testWidgets('onPressed が null なら無効として扱う', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const StButton(onPressed: null, child: Text('GO'))),
      );
      expect(
        tester.getSemantics(find.byType(StButton)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });
  });

  group('StSwitch', () {
    testWidgets('押すと反対の値で onChanged を呼ぶ', (tester) async {
      bool? changed;
      await tester.pumpWidget(
        _wrap(StSwitch(value: false, onChanged: (v) => changed = v)),
      );
      await tester.tap(find.byType(StSwitch));
      expect(changed, isTrue);
    });

    testWidgets('状態を semantics に出す', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(StSwitch(value: true, onChanged: (_) {})));
      expect(
        tester.getSemantics(find.byType(StSwitch)),
        isSemantics(hasToggledState: true, isToggled: true),
      );
      handle.dispose();
    });
  });

  group('StSegmentMeter', () {
    testWidgets('値の割合を semantics の value に出す', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const StSegmentMeter(value: 0.25, semanticsLabel: 'LEVEL')),
      );
      expect(
        tester.getSemantics(find.byType(StSegmentMeter)),
        isSemantics(label: 'LEVEL', value: '25%'),
      );
      handle.dispose();
    });

    testWidgets('値が変わるとコマ送りで進む', (tester) async {
      await tester.pumpWidget(_wrap(const StSegmentMeter(value: 0)));
      await tester.pumpWidget(_wrap(const StSegmentMeter(value: 1)));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('動きを減らす設定ではすぐに最終の状態になる', (tester) async {
      await tester.pumpWidget(
        _wrap(const StSegmentMeter(value: 0), disableAnimations: true),
      );
      await tester.pumpWidget(
        _wrap(const StSegmentMeter(value: 1), disableAnimations: true),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('StAgentScope', () {
    StThemeData? resolve(WidgetTester tester) =>
        StTheme.of(tester.element(find.byKey(const ValueKey('probe'))));

    Widget scope({required bool active, bool disableAnimations = false}) {
      return _wrap(
        StAgentScope(
          active: active,
          child: const _Counter(key: ValueKey('probe')),
        ),
        disableAnimations: disableAnimations,
      );
    }

    testWidgets('active の間はアクセントを補色にする', (tester) async {
      const base = StThemeData.light();
      await tester.pumpWidget(scope(active: false));
      expect(resolve(tester)!.accent, base.accent);
      expect(find.text('AGENT'), findsNothing);

      await tester.pumpWidget(scope(active: true));
      expect(resolve(tester)!.accent, base.agentAccent);
      expect(find.text('AGENT'), findsOneWidget);
    });

    testWidgets('切り替えても子の State と大きさが保たれる', (tester) async {
      await tester.pumpWidget(scope(active: false));
      await tester.tap(find.byType(_Counter));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);
      final before = tester.getRect(find.byType(_Counter));

      await tester.pumpWidget(scope(active: true));
      expect(find.text('1'), findsOneWidget);
      expect(tester.getRect(find.byType(_Counter)), before);

      await tester.pumpWidget(scope(active: false));
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('active の間は点線が流れる', (tester) async {
      await tester.pumpWidget(scope(active: true));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(scope(active: false));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('動きを減らす設定では点線を止める', (tester) async {
      await tester.pumpWidget(scope(active: true, disableAnimations: true));
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('AGENT'), findsOneWidget);
    });
  });

  testWidgets('StDotGrid は子を描く', (tester) async {
    await tester.pumpWidget(
      _wrap(const SizedBox(width: 100, height: 100, child: StDotGrid())),
    );
    expect(find.byType(StDotGrid), findsOneWidget);
  });
}

/// 押した回数を自分の State に持つ。State が保たれるかの確認に使う。
class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _count++),
      child: SizedBox(width: 40, height: 40, child: Text('$_count')),
    );
  }
}
