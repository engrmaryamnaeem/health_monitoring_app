import 'package:flutter_test/flutter_test.dart';
import 'package:health_monitoring_app/main.dart';

// Basic smoke test: verifies the app widget tree builds without throwing
// and that the splash screen's title text renders.
//
// NOTE: this does not (and cannot, without a Firebase emulator) test any
// actual Firebase Auth/Firestore/Storage behavior. Run this with:
//   flutter test
void main() {
  testWidgets('App boots and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthMonitoringApp());

    expect(find.text('HealthCare+'), findsOneWidget);
  });
}
