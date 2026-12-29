import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('nso', [
  UnitLocale(
    'nso',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal2,
    common2,
  ),
]);
