import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/src/foundation/pressable.dart';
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
        _wrap(StButton(onPressed: () => count++, label: 'GO')),
      );
      await tester.tap(find.text('GO'));
      expect(count, 1);
    });

    testWidgets('onPressed が null なら無効として扱う', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const StButton(onPressed: null, label: 'GO')),
      );
      expect(
        tester.getSemantics(find.byType(StButton)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });
    testWidgets('ラベルは大文字で出し、読み上げには元の文字を使う', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(StButton(onPressed: () {}, label: 'Save')));
      expect(find.text('SAVE'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(StButton)),
        isSemantics(label: 'Save', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('大きさごとに高さが変わる', (tester) async {
      const theme = StThemeData.light();
      for (final (size, height) in [
        (StButtonSize.sm, theme.space(7)),
        (StButtonSize.md, theme.space(9)),
        (StButtonSize.lg, theme.space(11)),
      ]) {
        await tester.pumpWidget(
          _wrap(StButton(onPressed: () {}, label: 'GO', size: size)),
        );
        expect(tester.getSize(find.byType(StButton)).height, height);
      }
    });

    testWidgets('横に伸ばしても、中身は真ん中に置く', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 300,
            child: StButton(onPressed: () {}, label: 'GO'),
          ),
        ),
      );
      final button = tester.getRect(find.byType(StButton));
      final text = tester.getRect(find.text('GO'));
      expect(button.width, 300);
      expect(text.center.dx, moreOrLessEquals(button.center.dx));
      expect(text.center.dy, moreOrLessEquals(button.center.dy));
    });

    Color fillOf(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(StButton),
          matching: find.byType(DecoratedBox),
        ),
      );
      return (box.decoration as BoxDecoration).color!;
    }

    testWidgets('ホバーすると塗りの色が少し変わる', (tester) async {
      // テストの環境は既定でタッチ用の見せ方になり、ホバーが出ないので切り替える。
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      const theme = StThemeData.light();
      await tester.pumpWidget(_wrap(StButton(onPressed: () {}, label: 'GO')));
      expect(fillOf(tester), theme.accent);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(StButton)));
      await tester.pump();
      expect(
        fillOf(tester),
        Color.alphaBlend(
          theme.foreground.withValues(alpha: StButton.hoverOverlay),
          theme.accent,
        ),
      );
    });

    Widget keyboardButton(VoidCallback onPressed) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: StButton(onPressed: onPressed, label: 'GO', autofocus: true),
    );

    testWidgets('secondary は foreground で塗り、押している間は反転する', (tester) async {
      for (final theme in const [StThemeData.light(), StThemeData.dark()]) {
        await tester.pumpWidget(
          _wrap(
            StButton(
              onPressed: () {},
              label: 'GO',
              variant: StButtonVariant.secondary,
            ),
            theme: theme,
          ),
        );
        expect(fillOf(tester), theme.foreground);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(StButton)),
        );
        await tester.pump();
        expect(fillOf(tester), theme.background);
        await gesture.up();
        await tester.pump();
        expect(fillOf(tester), theme.foreground);
      }
    });

    testWidgets('Enter で押すと一瞬だけ反転する', (tester) async {
      const theme = StThemeData.light();
      var count = 0;
      await tester.pumpWidget(_wrap(keyboardButton(() => count++)));
      await tester.pump();
      expect(fillOf(tester), theme.accent);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(count, 1);
      expect(fillOf(tester), theme.onAccent);

      await tester.pump(Pressable.keyPressDuration);
      expect(fillOf(tester), theme.accent);
    });

    testWidgets('動きを減らす設定なら、キーで押しても反転しない', (tester) async {
      const theme = StThemeData.light();
      var count = 0;
      await tester.pumpWidget(
        _wrap(keyboardButton(() => count++), disableAnimations: true),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(count, 1);
      expect(fillOf(tester), theme.accent);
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
