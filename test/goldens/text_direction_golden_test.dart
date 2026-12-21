// Visual check of layout direction. Renders the input and the picker sheet as the locale changes.
//
// Uses real macOS fonts (Arial Unicode for Latin + Arabic, Apple Color Emoji for flags), so it runs on
// macOS only and is skipped elsewhere. Regenerate with:
//   fvm flutter test --update-goldens test/goldens/text_direction_golden_test.dart
@Tags(['golden'])
library;

import 'dart:io';

import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _textFont = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
const _emojiFont = '/System/Library/Fonts/Apple Color Emoji.ttc';

final _skip = !Platform.isMacOS || !File(_textFont).existsSync() ? 'needs macOS system fonts' : null;

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

Future<void> _loadFonts() async {
  await _loadFont('Roboto', _textFont);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await _loadFont('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  }
  if (File(_emojiFont).existsSync()) await _loadFont('AppleColorEmoji', _emojiFont);
}

/// The demo page: both layouts, each with an invalid number so the error line shows too.
class _Demo extends StatelessWidget {
  const _Demo({required this.locale, required this.egypt, required this.kuwait, this.textDirection});

  final String locale;
  final TextDirection? textDirection;
  final TextEditingController egypt;
  final TextEditingController kuwait;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto', fontFamilyFallback: const ['AppleColorEmoji']),
      home: Scaffold(
        body: DefaultTextStyle.merge(
          style: const TextStyle(fontFamilyFallback: ['AppleColorEmoji']),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'locale: $locale · textDirection: ${textDirection?.name ?? 'null'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                CountryPhoneInput(
                  controller: egypt,
                  onCountryChanged: (_) {},
                  initialCountry: 'EG',
                  locale: locale,
                  textDirection: textDirection,
                  dialCodeDisplay: DialCodeDisplay.inBox,
                  autovalidateMode: AutovalidateMode.always,
                  clearTextOnCountryChange: false,
                ),
                const SizedBox(height: 16),
                CountryPhoneInput(
                  controller: kuwait,
                  onCountryChanged: (_) {},
                  initialCountry: 'KW',
                  locale: locale,
                  textDirection: textDirection,
                  layout: CountryPhoneInputLayout.inlinePrefix,
                  countryIdentifierDisplay: CountryIdentifierDisplay.isoCode,
                  autovalidateMode: AutovalidateMode.always,
                  clearTextOnCountryChange: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('layout follows locale as it changes, and textDirection overrides it', (tester) async {
    tester.view.physicalSize = const Size(800, 1300);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final egypt = TextEditingController(text: '2012');
    final kuwait = TextEditingController(text: '123');
    addTearDown(egypt.dispose);
    addTearDown(kuwait.dispose);

    bool boxOnRight() =>
        tester.getCenter(find.byIcon(Icons.keyboard_arrow_down).first).dx > tester.getCenter(find.byType(TextField).first).dx;

    // 1. English → LTR.
    await tester.pumpWidget(_Demo(locale: 'en', egypt: egypt, kuwait: kuwait));
    await tester.pumpAndSettle();
    expect(boxOnRight(), isFalse);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/1_input_en.png'));

    // 2. Same widget, locale switched to Arabic → RTL, Arabic errors.
    await tester.pumpWidget(_Demo(locale: 'ar', egypt: egypt, kuwait: kuwait));
    await tester.pumpAndSettle();
    expect(boxOnRight(), isTrue);
    expect(find.text('يجب أن يبدأ رقم الهاتف بـ 1'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/2_input_ar.png'));

    // 3. Picker sheet opened from the Arabic input → RTL sheet.
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/3_sheet_ar.png'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // 4. Back to English → sheet is LTR.
    await tester.pumpWidget(_Demo(locale: 'en', egypt: egypt, kuwait: kuwait));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/4_sheet_en.png'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // 5. Arabic locale with a forced LTR direction → Arabic text, LTR layout.
    await tester.pumpWidget(_Demo(locale: 'ar', textDirection: TextDirection.ltr, egypt: egypt, kuwait: kuwait));
    await tester.pumpAndSettle();
    expect(boxOnRight(), isFalse);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/5_input_ar_forced_ltr.png'));
  }, skip: _skip != null);
}
