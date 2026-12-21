import 'package:flutter/widgets.dart';

const _rtlLanguageCodes = {'ar', 'fa', 'he', 'iw', 'ur', 'ps', 'ckb', 'sd', 'ug', 'yi', 'dv'};

/// Returns the text direction for [locale] (e.g. `ar`, `ar_EG`, `en-US`).
///
/// [TextDirection.rtl] for right-to-left languages (Arabic, Persian, Hebrew, Urdu, …), otherwise
/// [TextDirection.ltr].
TextDirection textDirectionForLocale(String locale) {
  final languageCode = locale.split(RegExp('[_-]')).first.toLowerCase();
  return _rtlLanguageCodes.contains(languageCode) ? TextDirection.rtl : TextDirection.ltr;
}
