## 0.9.2

- pub.dev score: silences the Flutter 3.47+ deprecation of `package:flutter/material.dart` in the package source, formats `country_model.dart`, and points `repository` at the `dev` branch so pub.dev can verify it. No API or behavior changes; still supports Flutter 3.7+.

## 0.9.1

- Repository moved to [theaddresstech/customized_country_phone_picker](https://github.com/theaddresstech/customized_country_phone_picker). `homepage`, `repository`, `issue_tracker` and README image links now point there. No code changes.

## 0.9.0

- **Arrow position:** new `CountryBoxDecoration.arrowPosition` (`CountryArrowPosition.leading` or `trailing`, default `trailing`). Leading puts the dropdown arrow before the flag / ISO code and dial code (`▾ 🇪🇬 +20`), in the country box and the inline prefix. It follows the text direction (leading is on the right in RTL). Available on all presets.
- Example app: **Country Box** tab has a leading-arrow card.

## 0.8.2

- **Autofill:** new `CountryPhoneInput.autofillHints`, passed to the phone text field (same as `TextField.autofillHints`, default empty). Use `[AutofillHints.telephoneNumberNational]` so the keyboard and password managers can fill the user's number, for example together with the password on a login form wrapped in an `AutofillGroup`.

## 0.8.1

- README: screenshots retaken from the example app on an iOS simulator, matching the current example (inline prefix on the signup screen, new tabs). The RTL section now shows real English / Arabic screenshots instead of test renders.

## 0.8.0

- **Layout direction:** new `CountryPhoneInput.textDirection`. When `null`, the input and the country picker are laid out from `locale`: right-to-left for `ar` (and other RTL languages), left-to-right otherwise. When set, it forces that direction regardless of `locale`. `CountryPickerBottomSheet.show` and `CountryPickerDialog.show` take the same `textDirection` parameter.
- Dial codes (`+20`, `(+20)`) are always rendered left-to-right, so they don't flip to `20+` in RTL.
- New helper `textDirectionForLocale(String locale)`.
- **Arabic picker search:** the search hint is `بحث` and the clear button tooltip is `مسح` when `locale` is `ar`. A `sheetSearchHint` or `clearButtonTooltip` you set still takes precedence. `CountryPhonePickerThemeData.sheetSearchHint` is now `String?` (default `null`, meaning "from locale") instead of defaulting to `'Search'`.
- **Heads-up:** the direction used to come from the surrounding `Directionality`. Now `locale` decides it, and `locale` defaults to `en`. An RTL app that doesn't pass `locale: 'ar'` (or `textDirection: TextDirection.rtl`) will now see an LTR input.
- **Fix:** `CountryPhoneInput` re-validates when `locale` changes, so a visible error switches language immediately instead of on the next keystroke.
- Example app: new **Validation** tab with an English / العربية toggle and tap-to-try sample numbers for Egypt and Kuwait.

## 0.7.0

- **Clearer length message:** when a country's `minLength == maxLength`, the error reads `Phone number must be 10 digits` instead of `between 10 and 10 digits`.
- **First-digit validation:** new optional `CountryModel.validPrefixes` (allowed leading digits of the national number). Built in for all priority countries, checking the **first digit** of mobile numbers: Egypt `1`, Saudi Arabia `5`, UAE `5`, Kuwait `4/5/6/9`, Bahrain `3/6`, Oman `7/9`, Qatar `3/5/6/7`, Jordan `7`, Lebanon `3/7/8`, Iraq `7`. Runs before the length check and does not need strict mode, so the user sees *why* a number is wrong:
  - `PhoneValidationIssue.startsWithZero`: `Phone number should not start with 0`
  - `PhoneValidationIssue.invalidPrefix`: `Phone number must start with 1` (or `… with 4, 5, 6 or 9`)
  - Because these are mobile ranges, landline numbers in these countries are now rejected. Pass your own `countries` with `validPrefixes: null` to allow them.
- **Arabic validation messages:** default errors are in Arabic when `CountryPhoneInput.locale` is `ar` (the same setting used for country names), e.g. `يجب أن يبدأ رقم الهاتف بـ 1`. Also available via `defaultPhoneValidationMessage(..., locale: 'ar')`, `PhoneValidation.messageFor(..., locale:)` and `CountryModel.validatePhoneNumber(number, locale: 'ar')`. A custom `validationMessageBuilder` still takes precedence.
- New helpers: `PhoneValidation.validatePrefix`, `PhoneValidation.validateBasic` (empty, prefix, length) and `joinWithOr` (with `or` / `separator` for localized lists). `CountryModel.validateNationalDigitsIssue` / `validatePhoneNumber` now include the prefix check.
- **Heads-up:** `PhoneValidationIssue` has two new values. An exhaustive `switch` in a custom `validationMessageBuilder` must handle them, or fall back to `defaultPhoneValidationMessage`.

## 0.6.1

- **Fix max-length typing:** when typing digit-by-digit, input stops at the country's `maxLength` instead of truncating leading digits. Truncation from the start applies **only on paste** (multi-character insert or bulk change).

## 0.6.0

- **Inline country prefix:** `CountryPhoneInputLayout.inlinePrefix` embeds the country selector inside the phone field as a tappable prefix (e.g. `EG (+20) ▾`). Set via `CountryPhoneInput.layout` or `CountryPhonePickerThemeData.layout`.
- **Country identifier display:** `CountryIdentifierDisplay` (`flag` or `isoCode`) to show a flag emoji or ISO code (e.g. `EG`) in the country selector. Configurable globally in theme or per widget (`countryIdentifierDisplay`).
- **Paste truncation:** when pasted digits exceed the country's `maxLength`, the field keeps the **trailing** digits and drops leading ones (via `InternationalPasteFormatter.truncateToMaxLength`).
- **Custom hint:** optional `PhoneFieldDecoration.hintText` overrides the default example-number placeholder.
- **Exports:** `country_phone_input_layout.dart`, `country_identifier_display.dart`.
- Example app: new **Inline** demo tab; hero signup screen uses inline prefix layout.

## 0.5.0

- **Paste-to-detect:** pasting `+…`, `00…`, or a long digit string starting with a country calling code updates the selected country and strips the prefix in the field (`detectCountryOnPaste`, `pasteAmbiguityPolicy`).
- **Localized validation:** `PhoneValidationIssue`, `PhoneValidationContext`, `defaultPhoneValidationMessage`, and `CountryPhoneInput.validationMessageBuilder` / `autovalidateMode` for in-field errors; `CountryModel.validateNationalDigitsIssue` for structured length checks.
- **Strict validation:** `useStrictPhoneValidation` uses [phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser) (`PhoneValidationIssue.invalidNationalNumber`); new dependency `phone_numbers_parser`.
- `CountriesData.countriesMatchingLeadingDigits` for longest-prefix dial code matching.
- **Exports:** `phone_validation.dart`, `strict_phone_validator.dart`, `international_paste_formatter.dart` (`InternationalPasteFormatter`, `PasteAmbiguityPolicy`).

## 0.4.1

- Added `screenshots` in `pubspec.yaml` so pub.dev shows carousel and right-rail previews.
- README: pub.dev / GitHub status badges (version, points, popularity, license, stars).

## 0.4.0

- **Breaking:** `CountryPhoneInput` now clears the phone number text when the user picks a different country. Opt out with `clearTextOnCountryChange: false` to keep the previous behavior. Re-selecting the same country is a no-op.

## 0.3.3

- Rebuilt the `example/` app into a six-screen demo (hero signup, dial code modes, country box presets, phone field presets, picker presentation, themed search) with a brand-matched light/dark theme and an AppBar toggle.
- Added screenshots under `example/images/` and embedded them in the README next to the matching feature sections.
- No package API changes.

## 0.3.2

- Updated `LICENSE` copyright to Mustafa Younis.

## 0.3.1

- Shortened `pubspec.yaml` `description` to meet pub.dev length rules (60–180 characters).
- README: installation version, feature list, and examples aligned with dialog picker, search field theming, and `CountryPickerSearchDecoration`.

## 0.3.0

- Added `CountryPickerSearchDecoration` for granular styling of the picker search field (borders, fill, padding, hint, cursor, outlined/filled presets).
- Extended `CountryPhonePickerThemeData` with `searchFieldDecoration` and `copyWith`. `CountryPhoneInput.searchFieldDecoration` overrides the theme value for the picker only.
- Search field: optional custom `prefix` and `suffix` widgets; default clear control when the field is not empty (`showClearButton`, `clearIcon`, `clearIconColor`, `clearButton`, `clearButtonTooltip`).
- Picker search uses a `FocusNode` so focused border colors apply when using `CountryPickerSearchDecoration` (full `InputDecoration` via `sheetSearchDecoration` still overrides the built-in search layout).

## 0.2.0

- Fixed modal country picker so tapping the scrim dismisses the sheet (`DraggableScrollableSheet` no longer expands over the full screen).
- Added `CountryPickerPresentation` and `CountryPhoneInput.countryPickerPresentation` to open the list in a bottom sheet (default) or a centered dialog.
- Added `CountryPickerDialog.show` with the same options as the bottom sheet (`selectedIsoCode`, `locale`, `countries`, `priorityCountryCodes`, `theme`). Dialog uses `sheetBackgroundColor` and `sheetTopRadius` from the theme for surface and corner radius.

## 0.1.1

- Fixed country box and phone field height mismatch when displayed side by side

## 0.1.0

- Initial release
- `CountryPhoneInput` widget with country picker bottom sheet
- Three dial code display modes: `inField`, `inBox`, `hidden`
- `CountryBoxDecoration` with `pill`, `outlined`, `flat` presets
- `PhoneFieldDecoration` with `bordered`, `filled`, `underline` presets
- Bilingual country names (English + Arabic)
- Phone number length validation per country
- 80+ countries with emoji flags
- Zero external dependencies
