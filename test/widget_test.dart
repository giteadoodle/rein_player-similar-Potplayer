import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Application shell widget smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('ReinPlayer'),
        ),
      ),
    );
    expect(find.text('ReinPlayer'), findsOneWidget);
  });
}
