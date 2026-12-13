import 'package:flutter_test/flutter_test.dart';
import 'package:stipple_example/main.dart';

void main() {
  testWidgets('ギャラリーが起動する', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    expect(find.text('stipple gallery'), findsOneWidget);
  });
}
