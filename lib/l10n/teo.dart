import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('teo', [
  UnitLocale(
    'teo',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'teo-KE',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
]);
