import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('bho', [
  UnitLocale(
    'bho',
    const LocaleDigits(2406, ".", ",", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
]);
