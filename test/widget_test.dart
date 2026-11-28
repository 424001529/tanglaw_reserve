import 'package:flutter_test/flutter_test.dart';
import 'package:tanglaw_reserve/main.dart';

void main() {
  testWidgets('TanglawReserve smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TanglawReserveApp());
    expect(find.text('Access Campus Portal'), findsOneWidget);
  });
}