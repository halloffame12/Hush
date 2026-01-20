// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:hush/main.dart';

void main() {
  testWidgets('HUSH app launches', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HushApp());

    // Verify splash screen appears with HUSH title
    expect(find.text('HUSH'), findsOneWidget);
    expect(find.text('Silent presence, real conversation'), findsOneWidget);

    // Wait for navigation to entry screen
    await tester.pumpAndSettle();
  });
}
