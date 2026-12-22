/// Where the dropdown arrow sits in the country selector.
///
/// Positions follow the text direction: [leading] is the left side in LTR and the right side in RTL.
enum CountryArrowPosition {
  /// Arrow before the flag / ISO code and dial code (e.g. "▾ 🇪🇬 +20").
  leading,

  /// Arrow after the flag / ISO code and dial code (e.g. "🇪🇬 +20 ▾"). The default.
  trailing,
}
