import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('smj', [
  UnitLocale(
    'smj',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
  UnitLocale(
    'smj-NO',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
]);
