import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('kab', [
  UnitLocale(
    'kab',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 1),
    cardinal17,
    common2,
  ),
]);
