import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CountryModel country(String iso) => CountriesData.findByIsoCode(iso)!;
  String? ar(String iso, String digits) => country(iso).validatePhoneNumber(digits, locale: 'ar');

  test('empty', () => expect(ar('EG', ''), 'رقم الهاتف مطلوب'));

  test('fixed length uses plural for ≤ 10', () {
    expect(ar('EG', '100'), 'يجب أن يتكون رقم الهاتف من 10 أرقام');
    expect(ar('SA', '5'), 'يجب أن يتكون رقم الهاتف من 9 أرقام');
  });

  test('fixed length uses singular accusative for ≥ 11', () {
    expect(country('CN').validatePhoneNumber('1', locale: 'ar'), 'يجب أن يتكون رقم الهاتف من 11 رقمًا');
  });

  test('length range', () => expect(ar('LB', '71'), 'يجب أن يتكون رقم الهاتف من 7 إلى 8 أرقام'));

  test('starts with zero', () => expect(ar('EG', '0100123456'), 'يجب ألا يبدأ رقم الهاتف بـ 0'));

  test('invalid prefix, single and multiple', () {
    expect(ar('EG', '2'), 'يجب أن يبدأ رقم الهاتف بـ 1');
    expect(ar('KW', '2'), 'يجب أن يبدأ رقم الهاتف بـ 4، 5، 6 أو 9');
  });

  test('invalid national number', () {
    expect(
      defaultPhoneValidationMessage(
        PhoneValidationIssue.invalidNationalNumber,
        PhoneValidationContext(country: country('CA'), nationalDigits: '0000000000'),
        locale: 'ar_EG',
      ),
      'رقم الهاتف غير صالح لهذه الدولة',
    );
  });

  test('English stays the default', () {
    expect(country('EG').validatePhoneNumber('2'), 'Phone number must start with 1');
  });

  test('every issue has a non-empty Arabic message', () {
    for (final issue in PhoneValidationIssue.values) {
      final msg = defaultPhoneValidationMessage(issue, PhoneValidationContext(country: country('KW'), nationalDigits: '2'), locale: 'ar');
      expect(msg, isNotEmpty, reason: issue.name);
      expect(RegExp(r'[a-zA-Z]').hasMatch(msg), isFalse, reason: '${issue.name}: $msg');
    }
  });

  testWidgets('CountryPhoneInput shows Arabic error when locale is ar', (tester) async {
    final controller = TextEditingController(text: '2');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CountryPhoneInput(
            controller: controller,
            onCountryChanged: (_) {},
            locale: 'ar',
            autovalidateMode: AutovalidateMode.always,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('يجب أن يبدأ رقم الهاتف بـ 1'), findsOneWidget);
  });

  testWidgets('switching locale re-renders the current error', (tester) async {
    final controller = TextEditingController(text: '2');
    Widget build(String locale) => MaterialApp(
      home: Scaffold(
        body: CountryPhoneInput(
          controller: controller,
          onCountryChanged: (_) {},
          locale: locale,
          autovalidateMode: AutovalidateMode.always,
        ),
      ),
    );
    await tester.pumpWidget(build('en'));
    await tester.pump();
    expect(find.text('Phone number must start with 1'), findsOneWidget);

    await tester.pumpWidget(build('ar'));
    await tester.pump();
    expect(find.text('يجب أن يبدأ رقم الهاتف بـ 1'), findsOneWidget);
  });

  group('picker search hint', () {
    Future<void> openSheet(WidgetTester tester, String locale, {CountryPhonePickerThemeData? theme}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryPhoneInput(controller: TextEditingController(), onCountryChanged: (_) {}, locale: locale, theme: theme),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
      await tester.pumpAndSettle();
    }

    testWidgets('is Arabic when locale is ar', (tester) async {
      await openSheet(tester, 'ar');
      expect(find.text('بحث'), findsOneWidget);
      expect(find.text('Search'), findsNothing);
    });

    testWidgets('is English when locale is en', (tester) async {
      await openSheet(tester, 'en');
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('a custom sheetSearchHint wins over the locale', (tester) async {
      await openSheet(tester, 'ar', theme: const CountryPhonePickerThemeData(sheetSearchHint: 'ابحث عن دولة'));
      expect(find.text('ابحث عن دولة'), findsOneWidget);
      expect(find.text('بحث'), findsNothing);
    });

    testWidgets('clear button tooltip is Arabic when locale is ar', (tester) async {
      await openSheet(tester, 'ar');
      await tester.enterText(find.byType(TextField).last, 'م');
      await tester.pump();
      expect(find.byTooltip('مسح'), findsOneWidget);
    });
  });
}
