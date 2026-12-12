import 'package:flutter_test/flutter_test.dart';
import 'package:glass_bar_demo/main.dart';

void main() {
  testWidgets('boots', (WidgetTester tester) async {
    await tester.pumpWidget(const GlassBarDemoApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}
