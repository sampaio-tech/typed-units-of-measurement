import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('oka', [
  UnitLocale(
    'oka',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'oka-US',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
