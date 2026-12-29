import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('tok', [
  UnitLocale(
    'tok',
    const LocaleDigits(48, ",", " ", "-", 2, 2, 1),
    cardinal0,
    common2,
  ),
]);
