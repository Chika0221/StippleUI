import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stipple/stipple.dart';

void main() {
  testWidgets('StTheme.of は祖先のテーマを返す', (tester) async {
    late StThemeData resolved;
    await tester.pumpWidget(
      StTheme(
        data: const StThemeData.dark(),
        child: Builder(
          builder: (context) {
            resolved = StTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(resolved, const StThemeData.dark());
  });

  testWidgets('StTheme が無ければライトテーマを返す', (tester) async {
    late StThemeData resolved;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          resolved = StTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(resolved, const StThemeData.light());
  });
}
