import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('kw', [
  UnitLocale(
    'kw',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal25,
    common2,
  ),
]);
