import 'package:flutter_test/flutter_test.dart';
import 'package:glass_bar_demo/main.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const GlassBarDemoApp());
    expect(find.text('\u4e3b\u9875'), findsOneWidget);
  });
}
