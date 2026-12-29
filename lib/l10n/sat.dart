import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('sat', [
  UnitLocale(
    'sat',
    const LocaleDigits(7248, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
  UnitLocale(
    'sat-Deva',
    const LocaleDigits(2406, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
  UnitLocale(
    'sat-Olck',
    const LocaleDigits(7248, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
]);
