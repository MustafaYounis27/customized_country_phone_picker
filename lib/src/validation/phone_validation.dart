import 'package:flutter/widgets.dart';

import '../models/country_model.dart';
import 'strict_phone_validator.dart';

/// Reason a national phone number failed validation.
enum PhoneValidationIssue {
  /// No digits were entered.
  empty,

  /// Digit count is outside this country's [CountryModel.minLength] / [CountryModel.maxLength].
  lengthOutOfRange,

  /// Number starts with `0` (e.g. a local trunk prefix like `010…` in Egypt) but this
  /// country's [CountryModel.validPrefixes] don't allow a leading zero.
  startsWithZero,

  /// Number doesn't start with any of this country's [CountryModel.validPrefixes]
  /// (e.g. Egypt mobiles must start with `1`, Saudi mobiles with `5`).
  invalidPrefix,

  /// National number failed [phone_numbers_parser] pattern checks (strict mode).
  invalidNationalNumber,
}

/// Carries country and input for localized [PhoneValidationIssue] messages.
class PhoneValidationContext {
  /// Creates validation context.
  const PhoneValidationContext({required this.country, required this.nationalDigits});

  /// Selected country (dial code / ISO metadata).
  final CountryModel country;

  /// National significant number (digits only, no country prefix).
  final String nationalDigits;
}

/// Default messages for [PhoneValidationIssue] in English, or Arabic when [locale] starts with `ar`.
/// Pass a custom message builder on the phone field for other languages.
String defaultPhoneValidationMessage(PhoneValidationIssue issue, PhoneValidationContext ctx, {String locale = 'en'}) {
  if (locale.startsWith('ar')) return _arabicMessage(issue, ctx);
  switch (issue) {
    case PhoneValidationIssue.empty:
      return 'Phone number is required';
    case PhoneValidationIssue.lengthOutOfRange:
      final min = ctx.country.minLength;
      final max = ctx.country.maxLength;
      if (min == max) return 'Phone number must be $min digits';
      return 'Phone number must be between $min and $max digits';
    case PhoneValidationIssue.startsWithZero:
      return 'Phone number should not start with 0';
    case PhoneValidationIssue.invalidPrefix:
      return 'Phone number must start with ${joinWithOr(ctx.country.validPrefixes ?? const [])}';
    case PhoneValidationIssue.invalidNationalNumber:
      return 'Phone number is not valid for this country';
  }
}

String _arabicMessage(PhoneValidationIssue issue, PhoneValidationContext ctx) {
  // Arabic counted noun: 3–10 take the plural "أرقام", 11+ take the singular accusative "رقمًا".
  String digits(int n) => n <= 10 ? 'أرقام' : 'رقمًا';
  switch (issue) {
    case PhoneValidationIssue.empty:
      return 'رقم الهاتف مطلوب';
    case PhoneValidationIssue.lengthOutOfRange:
      final min = ctx.country.minLength;
      final max = ctx.country.maxLength;
      if (min == max) return 'يجب أن يتكون رقم الهاتف من $min ${digits(min)}';
      return 'يجب أن يتكون رقم الهاتف من $min إلى $max ${digits(max)}';
    case PhoneValidationIssue.startsWithZero:
      return 'يجب ألا يبدأ رقم الهاتف بـ 0';
    case PhoneValidationIssue.invalidPrefix:
      return 'يجب أن يبدأ رقم الهاتف بـ ${joinWithOr(ctx.country.validPrefixes ?? const [], or: 'أو', separator: '، ')}';
    case PhoneValidationIssue.invalidNationalNumber:
      return 'رقم الهاتف غير صالح لهذه الدولة';
  }
}

/// Joins [items] as `a, b, c or d` (used for allowed-prefix messages).
/// For Arabic pass `or: 'أو', separator: '، '`.
String joinWithOr(List<String> items, {String or = 'or', String separator = ', '}) {
  if (items.isEmpty) return '';
  if (items.length == 1) return items.first;
  return '${items.sublist(0, items.length - 1).join(separator)} $or ${items.last}';
}

/// Shared validation helpers for national (in-country) digit strings.
abstract final class PhoneValidation {
  /// Length-only check (same rules as pre-strict [CountryModel.validatePhoneNumber]).
  static PhoneValidationIssue? validateLengthOnly(CountryModel country, String nationalDigits) {
    if (nationalDigits.isEmpty) return PhoneValidationIssue.empty;
    if (nationalDigits.length < country.minLength || nationalDigits.length > country.maxLength) {
      return PhoneValidationIssue.lengthOutOfRange;
    }
    return null;
  }

  /// Checks [nationalDigits] against [CountryModel.validPrefixes].
  ///
  /// Returns `null` when the country defines no prefixes, when [nationalDigits] is empty,
  /// or when the input is a partial match of a multi-digit prefix.
  static PhoneValidationIssue? validatePrefix(CountryModel country, String nationalDigits) {
    final prefixes = country.validPrefixes;
    if (prefixes == null || prefixes.isEmpty || nationalDigits.isEmpty) return null;
    final matches = prefixes.any((p) => nationalDigits.startsWith(p) || p.startsWith(nationalDigits));
    if (matches) return null;
    if (nationalDigits.startsWith('0') && !prefixes.any((p) => p.startsWith('0'))) {
      return PhoneValidationIssue.startsWithZero;
    }
    return PhoneValidationIssue.invalidPrefix;
  }

  /// Empty check, prefix check ([CountryModel.validPrefixes]), then length check.
  ///
  /// Prefix runs before length so the user learns *why* a number is wrong as soon
  /// as the first wrong digit is typed.
  static PhoneValidationIssue? validateBasic(CountryModel country, String nationalDigits) {
    if (nationalDigits.isEmpty) return PhoneValidationIssue.empty;
    return validatePrefix(country, nationalDigits) ?? validateLengthOnly(country, nationalDigits);
  }

  /// [validateBasic] (empty, prefix, length), then optional strict pattern validation.
  static PhoneValidationIssue? validateNationalNumber({
    required CountryModel country,
    required String nationalDigits,
    bool strict = false,
  }) {
    final basicIssue = validateBasic(country, nationalDigits);
    if (basicIssue != null) return basicIssue;
    if (strict && !StrictPhoneValidator.isValidNational(country, nationalDigits)) {
      return PhoneValidationIssue.invalidNationalNumber;
    }
    return null;
  }

  /// Maps an issue to [defaultPhoneValidationMessage] (in [locale]) or a custom [builder].
  static String messageFor(
    PhoneValidationIssue issue,
    PhoneValidationContext ctx, {
    String Function(BuildContext context, PhoneValidationIssue issue, PhoneValidationContext ctx)? builder,
    required BuildContext context,
    String locale = 'en',
  }) {
    if (builder != null) {
      return builder(context, issue, ctx);
    }
    return defaultPhoneValidationMessage(issue, ctx, locale: locale);
  }
}
