// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:dr_screening_app/main.dart';
import 'package:dr_screening_app/services/tflite_service.dart';

void main() {
  testWidgets('App build test', (WidgetTester tester) async {
    final service = TfliteService();
    await tester.pumpWidget(OculoScreenApp(tfliteService: service));
    expect(find.text('OculoScreen DR'), findsOneWidget);
  });
}
