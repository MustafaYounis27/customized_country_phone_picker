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

    test('wrong first digit is reported as invalidPrefix', () {
      expect(eg.validateNationalDigitsIssue('2001234567'), PhoneValidationIssue.invalidPrefix);
      expect(eg.validateNationalDigitsIssue('9'), PhoneValidationIssue.invalidPrefix);
      expect(message(eg, '2'), 'Phone number must start with 1');
    });

    test('only the first digit is checked', () {
      expect(eg.validateNationalDigitsIssue('1'), PhoneValidationIssue.lengthOutOfRange);
      expect(eg.validateNationalDigitsIssue('1301234567'), isNull);
      expect(eg.validateNationalDigitsIssue('1001234567'), isNull);
    });
  });

  test('Saudi Arabia must start with 5', () {
    final sa = CountriesData.findByIsoCode('SA')!;
    expect(sa.validateNationalDigitsIssue('412345678'), PhoneValidationIssue.invalidPrefix);
    expect(message(sa, '4'), 'Phone number must start with 5');
    expect(sa.validateNationalDigitsIssue('512345678'), isNull);
  });

  test('multiple allowed first digits are listed (Kuwait)', () {
    final kw = CountriesData.findByIsoCode('KW')!;
    expect(message(kw, '2'), 'Phone number must start with 4, 5, 6 or 9');
  });

  group('Egypt (cont.)', () {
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

  test('all priority countries define first-digit prefixes', () {
    for (final c in CountriesData.priorityCountries) {
      expect(c.validPrefixes, isNotNull, reason: c.isoCode);
      expect(c.validPrefixes!.every((p) => p.length == 1), isTrue, reason: c.isoCode);
    }
  });

  // Cross-check the built-in prefix data against libphonenumber metadata:
  // every allowed first digit must begin at least one number the parser accepts.
  group('built-in validPrefixes agree with phone_numbers_parser', () {
    bool someValidNumberStartsWith(CountryModel c, String p) {
      for (var len = c.minLength; len <= c.maxLength; len++) {
        for (var a = 0; a <= 9; a++) {
          for (var b = 0; b <= 9; b++) {
            final n = '$p$a$b'.padRight(len, '1');
            if (n.length == len && StrictPhoneValidator.isValidNational(c, n)) return true;
          }
        }
      }
      return false;
    }

    for (final c in CountriesData.all.where((c) => c.validPrefixes != null)) {
      test(c.isoCode, () {
        expect(StrictPhoneValidator.isValidNational(c, c.exampleNumber!), isTrue, reason: 'example');
        expect(c.validateNationalDigitsIssue(c.exampleNumber!), isNull, reason: 'example');
        for (final p in c.validPrefixes!) {
          expect(someValidNumberStartsWith(c, p), isTrue, reason: 'prefix $p');
        }
      });
    }
  });
}
