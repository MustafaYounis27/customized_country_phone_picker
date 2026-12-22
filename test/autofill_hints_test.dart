import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<TextField> pumpField(WidgetTester tester, {Iterable<String>? autofillHints, PhoneFieldDecoration? decoration}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body:
              autofillHints == null
                  ? CountryPhoneInput(controller: TextEditingController(), onCountryChanged: (_) {}, phoneFieldDecoration: decoration)
                  : CountryPhoneInput(
                    controller: TextEditingController(),
                    onCountryChanged: (_) {},
                    phoneFieldDecoration: decoration,
                    autofillHints: autofillHints,
                  ),
        ),
      ),
    );
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('autofillHints is empty by default', (tester) async {
    final field = await pumpField(tester);
    expect(field.autofillHints, isEmpty);
  });

  testWidgets('autofillHints reaches the phone text field', (tester) async {
    final field = await pumpField(tester, autofillHints: const [AutofillHints.telephoneNumberNational]);
    expect(field.autofillHints, [AutofillHints.telephoneNumberNational]);
  });

  testWidgets('autofillHints reaches the text field with inputDecorationOverride', (tester) async {
    final field = await pumpField(
      tester,
      autofillHints: const [AutofillHints.telephoneNumber],
      decoration: const PhoneFieldDecoration(inputDecorationOverride: InputDecoration(border: OutlineInputBorder())),
    );
    expect(field.autofillHints, [AutofillHints.telephoneNumber]);
  });
}
