import 'package:flutter/material.dart';
import 'package:customized_country_phone_picker/customized_country_phone_picker.dart';

import '../widgets/demo_card.dart';
import '../widgets/section_header.dart';

/// A sample input the user can tap to fill the field, with a short caption.
class _Sample {
  const _Sample(this.digits, this.caption);

  final String digits;
  final String caption;
}

class ValidationScreen extends StatefulWidget {
  const ValidationScreen({super.key});

  @override
  State<ValidationScreen> createState() => _ValidationScreenState();
}

class _ValidationScreenState extends State<ValidationScreen> with AutomaticKeepAliveClientMixin {
  final _egypt = TextEditingController();
  final _kuwait = TextEditingController();
  String _locale = 'ar';

  static const _egyptSamples = [
    _Sample('0100123456', 'starts with 0'),
    _Sample('2001234567', 'wrong first digit'),
    _Sample('100', 'too short'),
    _Sample('1001234567', 'valid'),
  ];

  static const _kuwaitSamples = [_Sample('22123456', 'landline (2)'), _Sample('5001', 'too short'), _Sample('50012345', 'valid')];

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _egypt.dispose();
    _kuwait.dispose();
    super.dispose();
  }

  void _fill(TextEditingController controller, String digits) {
    controller.value = TextEditingValue(text: digits, selection: TextSelection.collapsed(offset: digits.length));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isArabic = _locale == 'ar';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SectionHeader(
            title: 'Validation messages',
            subtitle: 'Errors say why a number is invalid, in English or Arabic (locale: \'ar\').',
          ),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'ar', label: Text('العربية'))],
            selected: {_locale},
            onSelectionChanged: (s) => setState(() => _locale = s.first),
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ValidationDemo(
                  label: isArabic ? 'مصر — يبدأ بـ 1، 10 أرقام' : 'Egypt — starts with 1, 10 digits',
                  isoCode: 'EG',
                  locale: _locale,
                  controller: _egypt,
                  samples: _egyptSamples,
                  onSample: (d) => _fill(_egypt, d),
                ),
                const SizedBox(height: 16),
                _ValidationDemo(
                  label: isArabic ? 'الكويت — يبدأ بـ 4، 5، 6 أو 9' : 'Kuwait — starts with 4, 5, 6 or 9',
                  isoCode: 'KW',
                  locale: _locale,
                  controller: _kuwait,
                  samples: _kuwaitSamples,
                  onSample: (d) => _fill(_kuwait, d),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationDemo extends StatelessWidget {
  const _ValidationDemo({
    required this.label,
    required this.isoCode,
    required this.locale,
    required this.controller,
    required this.samples,
    required this.onSample,
  });

  final String label;
  final String isoCode;
  final String locale;
  final TextEditingController controller;
  final List<_Sample> samples;
  final ValueChanged<String> onSample;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return DemoCard(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CountryPhoneInput(
            controller: controller,
            initialCountry: isoCode,
            locale: locale,
            autovalidateMode: AutovalidateMode.always,
            onCountryChanged: (_) {},
          ),
          const SizedBox(height: 12),
          Text(locale == 'ar' ? 'اضغط للتجربة:' : 'Tap to try:', style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in samples)
                Tooltip(
                  message: s.caption,
                  child: ActionChip(
                    // Digits always read left-to-right, even in an RTL layout.
                    label: Text(s.digits, textDirection: TextDirection.ltr),
                    onPressed: () => onSample(s.digits),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
