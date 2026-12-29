import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('shi', [
  UnitLocale(
    'shi',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 1),
    cardinal36,
    common2,
  ),
  UnitLocale(
    'shi-Latn',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 1),
    cardinal36,
    common2,
  ),
  UnitLocale(
    'shi-Tfng',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 1),
    cardinal36,
    common2,
  ),
]);
