import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('tn', [
  UnitLocale(
    'tn',
    const LocaleDigits(48, ".", "'", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'tn-BW',
    const LocaleDigits(48, ".", "'", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
]);
