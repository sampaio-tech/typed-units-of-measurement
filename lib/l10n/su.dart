import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('su', [
  UnitLocale(
    'su',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal0,
    common3,
  ),
  UnitLocale(
    'su-Latn',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal0,
    common3,
  ),
]);
