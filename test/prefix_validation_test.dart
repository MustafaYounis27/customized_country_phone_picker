import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final eg = CountriesData.findByIsoCode('EG')!;

  String message(CountryModel c, String digits) => c.validatePhoneNumber(digits) ?? '';

  group('length message', () {
    test('says "must be N digits" when min == max', () {
      expect(message(eg, '100'), 'Phone number must be 10 digits');
    });

    test('says "between" when min != max', () {
      final lb = CountriesData.findByIsoCode('LB')!;
      expect(message(lb, '71'), 'Phone number must be between 7 and 8 digits');
    });
  });

  group('prefix validation (Egypt)', () {
    test('leading 0 is reported as startsWithZero', () {
      expect(eg.validateNationalDigitsIssue('0100123456'), PhoneValidationIssue.startsWithZero);
      expect(eg.validateNationalDigitsIssue('0'), PhoneValidationIssue.startsWithZero);
      expect(message(eg, '0100123456'), 'Phone number should not start with 0');
    });

    test('wrong first digits are reported as invalidPrefix', () {
      expect(eg.validateNationalDigitsIssue('2001234567'), PhoneValidationIssue.invalidPrefix);
      expect(eg.validateNationalDigitsIssue('1301234567'), PhoneValidationIssue.invalidPrefix);
      expect(message(eg, '2'), 'Phone number must start with 10, 11, 12 or 15');
    });

    test('partial input that can still match is not a prefix error', () {
      expect(eg.validateNationalDigitsIssue('1'), PhoneValidationIssue.lengthOutOfRange);
      expect(eg.validateNationalDigitsIssue('15'), PhoneValidationIssue.lengthOutOfRange);
    });

    test('valid numbers pass for every prefix', () {
      for (final p in ['10', '11', '12', '15']) {
        expect(eg.validateNationalDigitsIssue('${p}01234567'), isNull, reason: p);
      }
    });

    test('widget path (validateNationalNumber) applies prefix check without strict', () {
      expect(PhoneValidation.validateNationalNumber(country: eg, nationalDigits: '0100123456'), PhoneValidationIssue.startsWithZero);
    });
  });

  test('countries without validPrefixes skip the prefix check', () {
    final ca = CountriesData.findByIsoCode('CA')!;
    expect(ca.validPrefixes, isNull);
    expect(ca.validateNationalDigitsIssue('0123456789'), isNull);
  });

  test('joinWithOr', () {
    expect(joinWithOr(['5']), '5');
    expect(joinWithOr(['7', '8']), '7 or 8');
    expect(joinWithOr(['10', '11', '12']), '10, 11 or 12');
  });

  // Cross-check the built-in prefix data against libphonenumber metadata.
  group('built-in validPrefixes agree with phone_numbers_parser', () {
    for (final c in CountriesData.all.where((c) => c.validPrefixes != null)) {
      test(c.isoCode, () {
        expect(c.minLength, c.maxLength, reason: 'padding assumes a fixed length');
        expect(StrictPhoneValidator.isValidNational(c, c.exampleNumber!), isTrue, reason: 'example');
        expect(c.validateNationalDigitsIssue(c.exampleNumber!), isNull, reason: 'example');
        for (final p in c.validPrefixes!) {
          final n = p.padRight(c.maxLength, '1');
          expect(StrictPhoneValidator.isValidNational(c, n), isTrue, reason: '$p → $n');
        }
      });
    }
  });
}
