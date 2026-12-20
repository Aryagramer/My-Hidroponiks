import 'package:flutter_test/flutter_test.dart';
import 'package:heydro_monitor/main.dart';

void main() {
  testWidgets('My Hidroponikse smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HeydroMonitorApp());
    expect(find.text('My Hidroponikse'), findsOneWidget);
  });
}
