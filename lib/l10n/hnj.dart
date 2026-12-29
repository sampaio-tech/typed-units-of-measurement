import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('hnj', [
  UnitLocale(
    'hnj',
    const LocaleDigits(123200, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'hnj-Hmnp',
    const LocaleDigits(123200, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
