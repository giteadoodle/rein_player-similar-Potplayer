import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';

void main() {
  testWidgets('disabled menu item does not respond to taps', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RpMenuItem(
            text: 'Unavailable action',
            enabled: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Unavailable action'));
    expect(tapped, isFalse);
  });
}
