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

  group('asAgent', () {
    for (final theme in [const StThemeData.light(), const StThemeData.dark()]) {
      test('${theme.brightness.name}: accent を agentAccent に差し替える', () {
        final agent = theme.asAgent();
        expect(agent.accent, theme.agentAccent);
        expect(agent.onAccent, theme.onAgentAccent);
        expect(agent.foreground, theme.foreground);
      });

      test('${theme.brightness.name}: 2 回かけても結果が同じ', () {
        expect(theme.asAgent().asAgent(), theme.asAgent());
      });
    }
  });

  test('space は unit の倍数を返す', () {
    expect(const StThemeData.light().space(3), 12);
  });
}
