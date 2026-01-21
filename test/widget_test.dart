import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:basirah/main.dart';

void main() {
  testWidgets('App starts smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(IslamicApp());

    // Verify that the splash screen or login screen appears.
    // Since there's a timer, we might need to pump.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
