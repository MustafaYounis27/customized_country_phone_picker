import 'package:customized_country_phone_picker_example/screens/validation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('validation tab shows Arabic and English messages', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ValidationScreen())));
    await tester.pump();

    // Arabic is the default; both fields start empty.
    expect(find.text('رقم الهاتف مطلوب'), findsNWidgets(2));

    await tester.tap(find.widgetWithText(ActionChip, '0100123456'));
    await tester.pump();
    expect(find.text('يجب ألا يبدأ رقم الهاتف بـ 0'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, '22123456'));
    await tester.pump();
    expect(find.text('يجب أن يبدأ رقم الهاتف بـ 4، 5، 6 أو 9'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Phone number should not start with 0'), findsOneWidget);
    expect(find.text('Phone number must start with 4, 5, 6 or 9'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, '1001234567'));
    await tester.pump();
    expect(find.text('Phone number should not start with 0'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
