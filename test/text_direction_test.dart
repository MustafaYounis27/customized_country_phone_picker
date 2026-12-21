import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('textDirectionForLocale', () {
    test('Arabic and other RTL languages are rtl', () {
      for (final l in ['ar', 'ar_EG', 'ar-SA', 'AR', 'fa', 'he', 'ur']) {
        expect(textDirectionForLocale(l), TextDirection.rtl, reason: l);
      }
    });
    test('others are ltr', () {
      for (final l in ['en', 'en_US', 'fr', 'arn', '']) {
        expect(textDirectionForLocale(l), TextDirection.ltr, reason: l);
      }
    });
  });

  Future<void> pump(WidgetTester tester, {String locale = 'en', TextDirection? textDirection, TextDirection ambient = TextDirection.ltr}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: ambient,
          child: Scaffold(
            body: CountryPhoneInput(
              controller: TextEditingController(),
              onCountryChanged: (_) {},
              locale: locale,
              textDirection: textDirection,
              dialCodeDisplay: DialCodeDisplay.inBox,
            ),
          ),
        ),
      ),
    );
  }

  bool boxIsRightOfField(WidgetTester tester) {
    final box = tester.getCenter(find.byIcon(Icons.keyboard_arrow_down));
    final field = tester.getCenter(find.byType(TextField));
    return box.dx > field.dx;
  }

  testWidgets('null textDirection follows locale: ar is rtl', (tester) async {
    await pump(tester, locale: 'ar');
    expect(boxIsRightOfField(tester), isTrue);
  });

  testWidgets('null textDirection follows locale: en is ltr even under an rtl ambient', (tester) async {
    await pump(tester, locale: 'en', ambient: TextDirection.rtl);
    expect(boxIsRightOfField(tester), isFalse);
  });

  testWidgets('textDirection overrides locale', (tester) async {
    await pump(tester, locale: 'ar', textDirection: TextDirection.ltr);
    expect(boxIsRightOfField(tester), isFalse);
    await pump(tester, locale: 'en', textDirection: TextDirection.rtl);
    expect(boxIsRightOfField(tester), isTrue);
  });

  testWidgets('dial code stays ltr in rtl layout', (tester) async {
    await pump(tester, locale: 'ar');
    final dial = tester.widget<Text>(find.text('+20'));
    expect(dial.textDirection, TextDirection.ltr);
  });

  testWidgets('picker sheet uses the resolved direction', (tester) async {
    await pump(tester, locale: 'en', textDirection: TextDirection.rtl);
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pumpAndSettle();
    final sheetList = find.byType(ListView).first;
    expect(Directionality.of(tester.element(sheetList)), TextDirection.rtl);
  });
}
