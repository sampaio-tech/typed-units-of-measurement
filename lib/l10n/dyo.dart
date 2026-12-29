import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('dyo', [
  UnitLocale(
    'dyo',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
