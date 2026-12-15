import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_farm_app/main.dart';

void main() {
  testWidgets('SleepFarm app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SleepFarmApp());
    expect(find.text('Lịch ngủ thông minh'), findsOneWidget);
  });
}