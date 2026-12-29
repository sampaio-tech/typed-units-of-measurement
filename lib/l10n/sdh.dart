import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('sdh', [
  UnitLocale(
    'sdh',
    const LocaleDigits(1632, "٫", "٬", "\u061c-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'sdh-IQ',
    const LocaleDigits(1632, "٫", "٬", "\u061c-", 3, 3, 1),
    cardinal1,
    common2,
  ),
]);
