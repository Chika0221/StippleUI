import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/stipple.dart';
import 'package:stipple_example/main.dart';

void main() {
  testWidgets('ギャラリーが起動する', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    expect(find.text('STIPPLE GALLERY'), findsOneWidget);
  });

  testWidgets('AGENT を入れると区間が補色になる', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    final primary = find.text('PRIMARY');
    expect(
      StTheme.of(tester.element(primary)).accent,
      const StThemeData.dark().accent,
    );

    // 2 つ目のスイッチが AGENT。
    await tester.tap(find.byType(StSwitch).at(1));
    await tester.pump();
    expect(find.text('AGENT'), findsNWidgets(2));
    expect(
      StTheme.of(tester.element(primary)).accent,
      const StThemeData.dark().agentAccent,
    );

    // 流れ続ける点線を止めてから終える。
    await tester.tap(find.byType(StSwitch).at(1));
    await tester.pump();
  });

  testWidgets('DARK を切るとライトテーマになる', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.byType(StSwitch).first);
    await tester.pump();
    expect(
      StTheme.of(tester.element(find.text('PRIMARY'))),
      const StThemeData.light(),
    );
  });
}
