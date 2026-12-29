import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('bo', [
  UnitLocale(
    'bo',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'bo-IN',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
