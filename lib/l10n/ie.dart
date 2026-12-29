import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('ie', [
  UnitLocale(
    'ie',
    const LocaleDigits(48, ",", " ", "-", 3, 3, 2),
    cardinal5,
    common2,
  ),
]);
