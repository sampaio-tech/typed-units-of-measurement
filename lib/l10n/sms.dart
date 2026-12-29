import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('sms', [
  UnitLocale(
    'sms',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal24,
    common2,
  ),
]);
