import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:poultryguard_mobile/main.dart'; // From pubspec name

void main() {
  testWidgets('App launch and layout verification', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PoultryGuardApp());

    // Verify that the Dashboard screen title renders correctly
    expect(find.text('PoultryGuard Pro'), findsOneWidget);
  });
}
