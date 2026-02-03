// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:lunch_god/main.dart';

void main() {
  testWidgets('Lunch God app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LunchGodApp());

    // Verify that the app title is displayed.
    expect(find.text('午餐救星'), findsOneWidget);

    // Verify that the decide button exists.
    expect(find.text('决策！'), findsOneWidget);
  });
}
