import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MediBook smoke test shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('MediBook'))),
    );
    expect(find.text('MediBook'), findsOneWidget);
  });
}
