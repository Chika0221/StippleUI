import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/stipple.dart';

const _key = GlobalObjectKey<State>('page');

Widget _app({bool disableAnimations = false, int maxVisible = 3}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StTheme(
        data: const StThemeData.light(),
        child: StToaster(
          maxVisible: maxVisible,
          child: const SizedBox.expand(key: _key),
        ),
      ),
    ),
  );
}

StToasterState _toaster(WidgetTester tester) =>
    StToaster.of(tester.element(find.byKey(_key)));

void main() {
  testWidgets('show で出て、時間が来ると網点が消えてから取り除く', (tester) async {
    await tester.pumpWidget(_app());
    final handle = _toaster(tester)
        .show('Deploy finished', duration: const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Deploy finished'), findsOneWidget);
    expect(handle.isShowing, isTrue);

    await tester.pump(const Duration(seconds: 1));
    expect(handle.isShowing, isFalse);
    // 網点が消えるあいだはまだ残る。
    expect(find.text('Deploy finished'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Deploy finished'), findsNothing);
  });

  testWidgets('押すと閉じる', (tester) async {
    await tester.pumpWidget(_app(disableAnimations: true));
    _toaster(tester).show('Build started');
    await tester.pump();
    await tester.tap(find.text('Build started'));
    await tester.pump();
    expect(find.text('Build started'), findsNothing);
  });

  testWidgets('dismiss で閉じる。2 回呼んでもよい', (tester) async {
    await tester.pumpWidget(_app(disableAnimations: true));
    final handle = _toaster(tester).show('A');
    await tester.pump();
    handle.dismiss();
    handle.dismiss();
    await tester.pump();
    expect(find.text('A'), findsNothing);
  });

  testWidgets('maxVisible を超えたら古いものから閉じる', (tester) async {
    await tester.pumpWidget(_app(disableAnimations: true, maxVisible: 2));
    final toaster = _toaster(tester);
    final first = toaster.show('A');
    toaster.show('B');
    toaster.show('C');
    await tester.pump();
    expect(first.isShowing, isFalse);
    expect(find.text('A'), findsNothing);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    // 残りのタイマーを流す。
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('トーストは liveRegion として読み上げられる', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(disableAnimations: true));
    _toaster(tester).show('Tests passed');
    await tester.pump();
    expect(
      tester.getSemantics(find.byType(StToast)),
      isSemantics(isLiveRegion: true, label: 'Tests passed', isButton: true),
    );
    await tester.pump(const Duration(seconds: 5));
    handle.dispose();
  });
}
