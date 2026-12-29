import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('raj', [
  UnitLocale(
    'raj',
    const LocaleDigits(2406, ".", ",", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
