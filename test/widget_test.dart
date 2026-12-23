import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/settings/controller/menu_controller.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';

void main() {
  testWidgets('enabled menu item responds to taps',
      (WidgetTester tester) async {
    var tapped = false;
    Get.put(MainMenuController());
    addTearDown(Get.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RpMenuItem(
            text: 'Open media',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open media'));

    expect(tapped, isTrue);
  });
}
