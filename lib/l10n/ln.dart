import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('ln', [
  UnitLocale(
    'ln',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
  UnitLocale(
    'ln-AO',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
  UnitLocale(
    'ln-CF',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
  UnitLocale(
    'ln-CG',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
]);
