# customized_country_phone_picker

[![pub package](https://img.shields.io/pub/v/customized_country_phone_picker.svg)](https://pub.dev/packages/customized_country_phone_picker)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Customizable Flutter phone input with a country list in a **bottom sheet** or **dialog**, bilingual names (English & Arabic), validation, dial-code display modes, **inline country prefix**, and **themed picker search** (prefix/suffix widgets and clear control).

<p align="center">
  <img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/hero_light.png" alt="Signup form using CountryPhoneInput" width="320"/>
</p>

## Features

- Country picker as modal **bottom sheet** or **dialog** (`CountryPickerPresentation`)
- Searchable list (English, Arabic, dial code, ISO code)
- **Search field styling** via `CountryPickerSearchDecoration` (borders, fill, prefix/suffix, clear button)
- **Inline country prefix** — embed the country selector inside the phone field (`CountryPhoneInputLayout.inlinePrefix`)
- **Flag or ISO code** in the country selector (`CountryIdentifierDisplay.flag` / `isoCode`, e.g. `EG`)
- Three dial code display modes: `inField`, `inBox`, `hidden`
- Country box presets: `pill`, `outlined`, `flat`, with the arrow leading or trailing (`CountryArrowPosition`)
- Phone field presets: `bordered`, `filled`, `underline`
- Full theme customization via `CountryPhonePickerThemeData` (includes `copyWith`)
- Theme-aware defaults (reads from your app's Material `ThemeData`)
- 80+ countries with emoji flags and bilingual names
- Phone number length validation per country; optional **strict** pattern validation (`useStrictPhoneValidation`, powered by [phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser))
- **Paste-to-detect** for international numbers (`+…` / `00…`, and long digit pastes with multi-digit country codes)
- **Per-country max length** — typing stops at `maxLength`; pasted digits that exceed the limit keep the trailing digits (drops from the start)
- **RTL from locale**: `locale: 'ar'` lays out the input and picker right-to-left; `textDirection` forces a direction
- **Autofill** support (`autofillHints`) for the keyboard and password managers
- **Autovalidate** with localizable messages (`autovalidateMode`, `validationMessageBuilder`, `PhoneValidationIssue`)
- Dependency: [phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser) (Flutter SDK + this package)

## Installation

```yaml
dependencies:
  customized_country_phone_picker: ^0.8.2
```

## Quick Start

```dart
import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';

CountryPhoneInput(
  controller: phoneController,
  onCountryChanged: (country) {
    print('${country.dialCode} ${country.nameEn}');
  },
)
```

## Inline country prefix

Embed the country picker inside the phone field as a tappable prefix — e.g. `EG (+20) ▾` followed by the number input.

```dart
CountryPhoneInput(
  controller: ctrl,
  layout: CountryPhoneInputLayout.inlinePrefix,
  countryIdentifierDisplay: CountryIdentifierDisplay.isoCode, // or .flag
  countryBoxDecoration: const CountryBoxDecoration.flat(showArrow: true),
  phoneFieldDecoration: PhoneFieldDecoration.filled(
    hintText: 'Enter your phone number',
  ),
  onCountryChanged: (c) {},
)
```

Set globally via theme:

```dart
theme: CountryPhonePickerThemeData(
  layout: CountryPhoneInputLayout.inlinePrefix,
  countryIdentifierDisplay: CountryIdentifierDisplay.isoCode,
)
```

## Dial Code Display Modes

<img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/dial_modes_light.png" alt="Dial code display variants: in field, in box, hidden" width="320"/>

```dart
// Default: dial code as prefix in the text field
CountryPhoneInput(
  controller: ctrl,
  dialCodeDisplay: DialCodeDisplay.inField,
  onCountryChanged: (c) {},
)

// Dial code inside the country box
CountryPhoneInput(
  controller: ctrl,
  dialCodeDisplay: DialCodeDisplay.inBox,
  onCountryChanged: (c) {},
)

// Dial code hidden
CountryPhoneInput(
  controller: ctrl,
  dialCodeDisplay: DialCodeDisplay.hidden,
  onCountryChanged: (c) {},
)
```

> When using `CountryPhoneInputLayout.inlinePrefix`, the dial code is shown in the inline prefix widget (`(+20)`). The separate `DialCodeDisplay.inField` prefix is not duplicated.

## Country Box Presets

<img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/country_box_presets_light.png" alt="Country box presets: pill, outlined, flat" width="320"/>

```dart
CountryPhoneInput(controller: ctrl, countryBoxDecoration: const CountryBoxDecoration.pill(), onCountryChanged: (c) {})
CountryPhoneInput(controller: ctrl, countryBoxDecoration: const CountryBoxDecoration.outlined(), onCountryChanged: (c) {})
CountryPhoneInput(controller: ctrl, countryBoxDecoration: const CountryBoxDecoration.flat(), onCountryChanged: (c) {})
```

The arrow comes after the flag and dial code by default. Set `arrowPosition: CountryArrowPosition.leading` to put it first (`▾ 🇪🇬 +20`). It follows the text direction, so leading is on the right in RTL, and it applies to the inline prefix layout too.

```dart
CountryPhoneInput(
  controller: ctrl,
  dialCodeDisplay: DialCodeDisplay.inBox,
  countryBoxDecoration: const CountryBoxDecoration.pill(arrowPosition: CountryArrowPosition.leading),
  onCountryChanged: (c) {},
)
```

## Phone Field Presets

```dart
CountryPhoneInput(controller: ctrl, phoneFieldDecoration: const PhoneFieldDecoration.bordered(), onCountryChanged: (c) {})
CountryPhoneInput(controller: ctrl, phoneFieldDecoration: const PhoneFieldDecoration.filled(), onCountryChanged: (c) {})
CountryPhoneInput(controller: ctrl, phoneFieldDecoration: const PhoneFieldDecoration.underline(), onCountryChanged: (c) {})
```

Optional custom placeholder via `PhoneFieldDecoration.hintText` (defaults to the country's example number).

## Picker presentation (sheet vs dialog)

<img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/picker_presentation_dialog_light.png" alt="Country picker rendered as a dialog" width="320"/>

```dart
CountryPhoneInput(
  controller: ctrl,
  countryPickerPresentation: CountryPickerPresentation.dialog,
  onCountryChanged: (c) {},
)
```

## Search field theming

<img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/themed_search_open_dark.png" alt="Themed search field with custom prefix and border" width="320"/>

Use `CountryPhonePickerThemeData.searchFieldDecoration`, or pass `searchFieldDecoration` on `CountryPhoneInput` to override for that field only. For a full `InputDecoration`, set `sheetSearchDecoration` on the theme (it replaces the built-in search layout).

```dart
CountryPhoneInput(
  controller: ctrl,
  onCountryChanged: (c) {},
  theme: CountryPhonePickerThemeData(
    sheetSearchHint: 'Search country',
    searchFieldDecoration: CountryPickerSearchDecoration(
      borderRadius: 16,
      prefix: Icon(Icons.public),
      clearIcon: Icons.close,
    ),
  ),
)
```

## Full theme customization

```dart
CountryPhoneInput(
  controller: ctrl,
  onCountryChanged: (c) {},
  theme: CountryPhonePickerThemeData(
    layout: CountryPhoneInputLayout.inlinePrefix,
    countryIdentifierDisplay: CountryIdentifierDisplay.isoCode,
    dialCodeDisplay: DialCodeDisplay.inBox,
    countryBoxDecoration: CountryBoxDecoration.pill(backgroundColor: Colors.grey.shade100),
    phoneFieldDecoration: PhoneFieldDecoration.bordered(focusBorderColor: Colors.red, borderRadius: 16),
    sheetSearchHint: 'Find a country...',
    tileSelectedColor: Colors.red.withValues(alpha: 0.1),
  ),
)
```

## Paste-to-detect, autovalidate, and strict validation

Paste values such as `+20 100 123 4567` or `00201001234567` into the phone field to set Egypt and keep only the national digits (`detectCountryOnPaste`, default on). For shared prefixes such as `+1`, use `pasteAmbiguityPolicy` (`preferCurrentCountry`, `preferPriorityList`, or `firstAlphabeticalByIso`). Digit-only pastes that are only a single-digit calling code (e.g. US/CA) are **not** auto-detected unless the pasted text includes `+` or `00`.

When pasted digits exceed the country's `maxLength`, the field keeps the **last** `maxLength` digits (leading digits are dropped). This applies to both international and plain digit pastes. When **typing** digit-by-digit, input is blocked once `maxLength` is reached — leading digits are never removed by keystrokes.

Use `autovalidateMode` with an optional `validationMessageBuilder` to localize errors with your `AppLocalizations`. Enable `useStrictPhoneValidation` for [phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser) pattern checks after length validation.

Errors explain **why** a number is invalid. When a country's min and max length are equal, the message is `Phone number must be 10 digits`. Countries with `validPrefixes` report a wrong **first digit** before the length. This is built in for the priority countries (mobile ranges): EG `1`, SA `5`, AE `5`, KW `4/5/6/9`, BH `3/6`, OM `7/9`, QA `3/5/6/7`, JO `7`, LB `3/7/8`, IQ `7`.

| Input (Egypt) | Issue | English (default) | Arabic (`locale: 'ar'`) |
| --- | --- | --- | --- |
| `0100123456` | `startsWithZero` | Phone number should not start with 0 | يجب ألا يبدأ رقم الهاتف بـ 0 |
| `2001234567` | `invalidPrefix` | Phone number must start with 1 | يجب أن يبدأ رقم الهاتف بـ 1 |
| `100` | `lengthOutOfRange` | Phone number must be 10 digits | يجب أن يتكون رقم الهاتف من 10 أرقام |

Default messages follow the widget's `locale` (`'en'` or `'ar'`, the same setting used for country names). For other languages, use `validationMessageBuilder`.

Add or override prefixes for any country with `CountryModel(..., validPrefixes: ['5'])` in your own `countries` list.

```dart
CountryPhoneInput(
  controller: ctrl,
  onCountryChanged: (c) {},
  autovalidateMode: AutovalidateMode.onUserInteraction,
  useStrictPhoneValidation: true,
  pasteAmbiguityPolicy: PasteAmbiguityPolicy.preferCurrentCountry,
  validationMessageBuilder: (context, issue, validationCtx) {
    // return AppLocalizations.of(context)!.phoneError(issue.name);
    return defaultPhoneValidationMessage(issue, validationCtx);
  },
)
```

## Layout direction (RTL)

The input and its country picker are laid out from `locale`: right-to-left for `ar` (and other RTL languages), left-to-right otherwise. Pass `textDirection` to force a direction regardless of `locale`. Dial codes such as `+20` always read left-to-right.

| `locale: 'en'` | `locale: 'ar'` | `locale: 'ar'` picker |
| --- | --- | --- |
| <img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/rtl_input_en.png" alt="English input, left-to-right" width="240"/> | <img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/rtl_input_ar.png" alt="Arabic input, right-to-left" width="240"/> | <img src="https://raw.githubusercontent.com/MustafaYounis27/customized_country_phone_picker/main/example/images/rtl_sheet_ar.png" alt="Arabic country picker, right-to-left" width="240"/> |

```dart
// RTL, Arabic names, messages and search hint (بحث)
CountryPhoneInput(controller: ctrl, onCountryChanged: (c) {}, locale: 'ar')

// Arabic text, forced LTR layout
CountryPhoneInput(controller: ctrl, onCountryChanged: (c) {}, locale: 'ar', textDirection: TextDirection.ltr)
```

> **Upgrading from 0.7.x:** the direction used to come from the surrounding `Directionality`. An RTL app that doesn't pass `locale: 'ar'` (or `textDirection: TextDirection.rtl`) now gets an LTR input.

## Autofill

Pass `autofillHints` so iOS / Android autofill and password managers can fill the phone number. On a login form, wrap the phone and password fields in an `AutofillGroup` so a saved phone + password pair fills both at once.

```dart
AutofillGroup(
  child: Column(
    children: [
      CountryPhoneInput(
        controller: phoneController,
        onCountryChanged: (c) {},
        autofillHints: const [AutofillHints.telephoneNumberNational],
      ),
      TextField(obscureText: true, autofillHints: const [AutofillHints.password]),
    ],
  ),
)
```

Use `telephoneNumberNational` (number without the country code), since the country is picked separately.

## Standalone picker

```dart
final country = await CountryPickerBottomSheet.show(
  context,
  selectedIsoCode: 'EG',
  locale: 'ar', // RTL; pass textDirection to override
);

final countryFromDialog = await CountryPickerDialog.show(
  context,
  selectedIsoCode: 'EG',
  locale: 'ar',
);
```

## Example app

Run the included demo to explore all layouts and presets:

```bash
cd example
flutter run
```

Tabs: **Hero** (inline prefix signup), **Inline** (flag vs ISO code), **Dial Modes**, **Country Box**, **Phone Field**, **Picker**, **Themed Search**, **Validation** (English / Arabic messages and RTL).

## License

MIT
