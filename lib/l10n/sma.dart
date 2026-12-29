import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('sma', [
  UnitLocale(
    'sma',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
  UnitLocale(
    'sma-NO',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
]);
