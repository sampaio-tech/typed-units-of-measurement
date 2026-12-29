import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('rhg', [
  UnitLocale(
    'rhg',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'rhg-Rohg',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'rhg-Rohg-BD',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
