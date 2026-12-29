import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('ckb', [
  UnitLocale(
    'ckb',
    const LocaleDigits(1632, "٫", "٬", "\u200f-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'ckb-IR',
    const LocaleDigits(1632, "٫", "٬", "\u200f-", 3, 3, 1),
    cardinal1,
    common2,
  ),
]);
