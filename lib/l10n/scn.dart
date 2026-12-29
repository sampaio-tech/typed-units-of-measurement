import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('scn', [
  UnitLocale(
    'scn',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal10,
    common2,
  ),
]);
