import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('iu', [
  UnitLocale(
    'iu',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
  UnitLocale(
    'iu-Latn',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
]);
