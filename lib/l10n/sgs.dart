import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('sgs', [
  UnitLocale(
    'sgs',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal35,
    common2,
  ),
]);
