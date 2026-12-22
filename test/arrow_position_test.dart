import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    CountryArrowPosition? arrowPosition,
    String locale = 'en',
    CountryPhoneInputLayout layout = CountryPhoneInputLayout.separated,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CountryPhoneInput(
            controller: TextEditingController(),
            onCountryChanged: (_) {},
            locale: locale,
            layout: layout,
            dialCodeDisplay: DialCodeDisplay.inBox,
            countryIdentifierDisplay: CountryIdentifierDisplay.isoCode,
            countryBoxDecoration:
                arrowPosition == null ? const CountryBoxDecoration.pill() : CountryBoxDecoration.pill(arrowPosition: arrowPosition),
          ),
        ),
      ),
    );
  }

  double x(WidgetTester tester, Finder f) => tester.getCenter(f).dx;
  final arrow = find.byIcon(Icons.keyboard_arrow_down);
  final iso = find.text('EG');

  test('defaults to trailing in every preset', () {
    expect(const CountryBoxDecoration().arrowPosition, CountryArrowPosition.trailing);
    expect(const CountryBoxDecoration.pill().arrowPosition, CountryArrowPosition.trailing);
    expect(const CountryBoxDecoration.outlined().arrowPosition, CountryArrowPosition.trailing);
    expect(const CountryBoxDecoration.flat().arrowPosition, CountryArrowPosition.trailing);
  });

  group('country box', () {
    testWidgets('trailing (default): ISO code, dial code, then arrow', (tester) async {
      await pump(tester);
      expect(x(tester, iso), lessThan(x(tester, find.text('+20'))));
      expect(x(tester, find.text('+20')), lessThan(x(tester, arrow)));
    });

    testWidgets('leading: arrow, ISO code, then dial code', (tester) async {
      await pump(tester, arrowPosition: CountryArrowPosition.leading);
      expect(x(tester, arrow), lessThan(x(tester, iso)));
      expect(x(tester, iso), lessThan(x(tester, find.text('+20'))));
    });

    testWidgets('leading follows RTL: arrow on the right', (tester) async {
      await pump(tester, arrowPosition: CountryArrowPosition.leading, locale: 'ar');
      expect(x(tester, arrow), greaterThan(x(tester, iso)));
    });

    testWidgets('leading keeps one spacing between items and none at the ends', (tester) async {
      await pump(tester, arrowPosition: CountryArrowPosition.leading);
      final arrowRight = tester.getTopRight(arrow).dx;
      final isoLeft = tester.getTopLeft(iso).dx;
      expect(isoLeft - arrowRight, 4);
    });
  });

  group('inline prefix', () {
    testWidgets('trailing (default): ISO code, (+20), then arrow', (tester) async {
      await pump(tester, layout: CountryPhoneInputLayout.inlinePrefix);
      expect(x(tester, find.text('(+20)')), lessThan(x(tester, arrow)));
    });

    testWidgets('leading: arrow, ISO code, then (+20)', (tester) async {
      await pump(tester, layout: CountryPhoneInputLayout.inlinePrefix, arrowPosition: CountryArrowPosition.leading);
      expect(x(tester, arrow), lessThan(x(tester, iso)));
      expect(x(tester, iso), lessThan(x(tester, find.text('(+20)'))));
    });
  });
}
