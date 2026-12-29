import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('mni', [
  UnitLocale(
    'mni',
    const LocaleDigits(2534, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'mni-Beng',
    const LocaleDigits(2534, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'mni-Mtei',
    const LocaleDigits(44016, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
