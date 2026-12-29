import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('lrc', [
  UnitLocale(
    'lrc',
    const LocaleDigits(1776, "٫", "٬", "\u200e-\u200e", 3, 3, 1),
    cardinal0,
    common2,
  ),
  UnitLocale(
    'lrc-IQ',
    const LocaleDigits(1776, "٫", "٬", "\u200e-\u200e", 3, 3, 1),
    cardinal0,
    common2,
  ),
]);
