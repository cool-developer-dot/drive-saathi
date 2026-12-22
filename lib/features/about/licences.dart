import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _fonts = {
  'Inter': 'assets/fonts/OFL-Inter.txt',
  'Noto Naskh Arabic': 'assets/fonts/OFL-NotoNaskhArabic.txt',
  'Noto Nastaliq Urdu': 'assets/fonts/OFL-NotoNastaliqUrdu.txt',
};

/// Adds the fonts to the licence page. Packages add themselves. The files
/// are read only when the page opens.
void registerFontLicences() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: font, value: file) in _fonts.entries) {
    yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString(file));
  }
});
