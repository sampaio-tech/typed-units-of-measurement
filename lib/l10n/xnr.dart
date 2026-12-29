import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('xnr', [
  UnitLocale(
    'xnr',
    const LocaleDigits(48, ".", ",", "-", 3, 2, 1),
    cardinal0,
    common2,
  ),
]);
