import 'dart:convert';

import 'package:test/test.dart';
import 'package:typed_units_of_measurement/l10n/ak.dart' as ak;
import 'package:typed_units_of_measurement/l10n/ar.dart' as ar;
import 'package:typed_units_of_measurement/l10n/en.dart' as en;
import 'package:typed_units_of_measurement/l10n/es.dart' as es;
import 'package:typed_units_of_measurement/l10n/ff.dart' as ff;
import 'package:typed_units_of_measurement/l10n/fr.dart' as fr;
import 'package:typed_units_of_measurement/l10n/he.dart' as he;
import 'package:typed_units_of_measurement/l10n/hi.dart' as hi;
import 'package:typed_units_of_measurement/l10n/is.dart' as icelandic;
import 'package:typed_units_of_measurement/l10n/ja.dart' as ja;
import 'package:typed_units_of_measurement/l10n/lv.dart' as lv;
import 'package:typed_units_of_measurement/l10n/pl.dart' as pl;
import 'package:typed_units_of_measurement/l10n/pt.dart' as pt;
import 'package:typed_units_of_measurement/l10n/ru.dart' as ru;
import 'package:typed_units_of_measurement/l10n/sr.dart' as sr;
import 'package:typed_units_of_measurement/l10n/zh.dart' as zh;
import 'package:typed_units_of_measurement/localization.dart';

import 'support.dart';

void main() {
  final labels = UnitLocalizations([
    ak.catalog,
    ar.catalog,
    en.catalog,
    es.catalog,
    ff.catalog,
    fr.catalog,
    he.catalog,
    hi.catalog,
    icelandic.catalog,
    ja.catalog,
    lv.catalog,
    pl.catalog,
    pt.catalog,
    ru.catalog,
    sr.catalog,
    zh.catalog,
  ]);

  MeasurementFormatter format(String tag, {UnitWidth width = UnitWidth.long}) =>
      MeasurementFormatter.localized(labels.lookup(tag), width: width);

  test(
    'selection is immutable, explicit and independent of the host locale',
    () {
      final selected = [ar.catalog];
      final local = UnitLocalizations(selected);
      selected.add(fr.catalog);
      expect(local.lookup('fr'), isNull);
      expect(local.lookup('ar-EG')!.tag, 'ar-EG');
      expect(() => ar.catalog.locales.clear(), throwsUnsupportedError);
      expect(labels.lookup('xx-ZZ'), isNull);
      expect(labels.lookup('ar--SA'), isNull);
      expect(format('xx-ZZ').format(Units.meter(1)), '1 meter');
      expect(format('xx-ZZ').format(Units.meter(2)), '2 meters');
    },
  );

  test('case, aliases, scripts, default content, and regional plurals', () {
    for (final pair in {
      'pt_BR': 'pt',
      'en_US': 'en',
      'pt_LATN_pt': 'pt-PT',
      'Pt_AO': 'pt-AO',
      'ar_001': 'ar',
      'AR_arab_Eg': 'ar-EG',
      'ar-SA-u-nu-latn': 'ar-SA',
      'ar-ZZ': 'ar',
      'iw_IL': 'he',
      'sr_latn_RS': 'sr-Latn',
      'sr_ME': 'sr-Latn-ME',
      'zh_TW': 'zh-Hant',
      'zh-HK': 'zh-Hant-HK',
      'zh_Hant_MO': 'zh-Hant-MO',
      'es_AR': 'es-AR',
      'es-419': 'es-419',
    }.entries) {
      expect(labels.lookup(pair.key)?.tag, pair.value, reason: pair.key);
    }
    expect(format('pt_BR').format(Units.meter(0)), '0 metro');
    for (final tag in ['pt-PT', 'pt-AO', 'pt-MZ']) {
      expect(format(tag).format(Units.meter(0)), '0 metros');
    }
    expect(format('pt_BR').format(Units.usCup(2)), '2 xícaras');
    expect(format('pt_PT').format(Units.usCup(2)), '2 chávenas');
    expect(format('zh-TW').format(Units.meter(2)), '2 公尺');
  });

  test(
    'Arabic zero, one, two, few, many and other use the displayed decimal',
    () {
      for (final tag in ['ar', 'ar_EG', 'ar_SA']) {
        final locale = labels.lookup(tag)!;
        for (final entry in {
          '0': Cardinal.zero,
          '1': Cardinal.one,
          '2': Cardinal.two,
          '3': Cardinal.few,
          '5': Cardinal.few,
          '11': Cardinal.many,
          '21': Cardinal.many,
          '99': Cardinal.many,
          '100': Cardinal.other,
          '1.5': Cardinal.other,
          '-2.00': Cardinal.two,
          '9007199254741099': Cardinal.many,
        }.entries) {
          expect(
            locale.cardinal(entry.key),
            entry.value,
            reason: '$tag ${entry.key}',
          );
        }
      }
      expect(format('ar').format(Units.meter(0)), '0 متر');
      expect(format('ar').format(Units.meter(1)), 'متر');
      expect(format('ar').format(Units.meter(2)), '2 متر');
      expect(format('ar_EG').format(Units.meter(2)), '٢ متر');
      expect(format('ar_SA').format(Units.meter(2)), 'متران');
      expect(format('ar_EG').format(Units.meter(3)), '٣ أمتار');
      expect(format('ar_SA').format(Units.meter(11)), '١١ مترًا');
      expect(format('ar_EG').format(Units.meter(1.5)), '١٫٥ متر');
      final large = Units.meter.exact(Rational.parse('9007199254741099'));
      expect(format('ar').format(large), '9007199254741099 مترًا');
      expect(format('ar_EG').format(large), '٩٠٠٧١٩٩٢٥٤٧٤١٠٩٩ مترًا');
    },
  );

  test(
    'RTL minus signs and numberless dual forms preserve the sign and wire value',
    () {
      expect(format('ar').format(Units.meter(-1)), '\u200e-1 متر');
      expect(format('ar_EG').format(Units.meter(-2)), '\u061c-٢ متر');
      expect(format('ar_SA').format(Units.meter(-2)), '\u061c-٢ متر');
      expect(format('he').format(Units.meter(-2)), '\u200e-2 מטרים');
      expect(format('he_IL').format(Units.meter(1)), '1 מטר');
      expect(labels.lookup('he')!.cardinal('2'), Cardinal.two);
      final dual = Units.meter(2);
      final editable = MeasurementFormatter.localized(
        labels.lookup('ar_SA'),
        display: UnitDisplay.identifier,
      );
      expect(editable.format(dual), '٢ m');
      expect(jsonEncode(dual), '{"value":"2","unit":"m"}');
      final arabic = MeasurementFormatter.localized(
        labels.lookup('ar_EG'),
        grouping: true,
      );
      expect(arabic.format(Units.meter(-1234.5)), '\u061c-١٬٢٣٤٫٥ متر');
    },
  );

  test('patterns preserve placement, exact spacing and width', () {
    expect(
      format('ak', width: UnitWidth.short).format(Units.item(1)),
      'adeɛ 1',
    );
    expect(
      format('en_US', width: UnitWidth.short).format(Units.meter(2)),
      '2 m',
    );
    expect(
      format('en_US', width: UnitWidth.narrow).format(Units.meter(2)),
      '2m',
    );
    expect(format('ja').format(Units.meter(2)), '2 メートル');
    expect(format('es').format(Units.meter(1.5)), '1,5 metros');
    expect(format('fr').format(Units.meter(1.5)), '1,5\u00a0mètre');
    expect(
      format('fr', width: UnitWidth.short).format(Units.meter(2)),
      '2\u202fm',
    );
    expect(
      MeasurementFormatter.localized(
        labels.lookup('hi_IN'),
        grouping: true,
        display: UnitDisplay.numberOnly,
      ).format(Units.meter(1234567)),
      '12,34,567',
    );
    expect(
      MeasurementFormatter.localized(
        labels.lookup('es'),
        grouping: true,
      ).format(Units.meter(1234)),
      '1234 metros',
    );
  });

  test(
    'non-BMP digits, trailing zeros and large fraction operands stay exact',
    () {
      final formatAdlam = MeasurementFormatter.localized(
        labels.lookup('ff-Adlm'),
        display: UnitDisplay.numberOnly,
      );
      expect(
        formatAdlam.format(Units.meter(12.5)),
        '\u{1e951}\u{1e952}.\u{1e955}',
      );
      final digits = '9' * 122;
      final latvian = labels.lookup('lv')!;
      final icelandic = labels.lookup('is')!;
      expect(latvian.cardinal('0.${digits}21'), Cardinal.one);
      expect(latvian.cardinal('0.${digits}2100'), Cardinal.other);
      expect(icelandic.cardinal('0.${digits}2100'), Cardinal.one);
      expect(icelandic.cardinal('0.${digits}1100'), Cardinal.other);
    },
  );

  test('Slavic plurals distinguish teens, last digits and fractions', () {
    for (final entry in {
      1: 'метр',
      2: 'метра',
      3: 'метра',
      5: 'метров',
      11: 'метров',
      21: 'метр',
    }.entries) {
      expect(
        format('ru').format(Units.meter(entry.key)),
        '${entry.key} ${entry.value}',
      );
    }
    for (final entry in {
      1: 'metr',
      2: 'metry',
      3: 'metry',
      5: 'metrów',
      11: 'metrów',
      21: 'metrów',
    }.entries) {
      expect(
        format('pl').format(Units.meter(entry.key)),
        '${entry.key} ${entry.value}',
      );
    }
    expect(format('pl').format(Units.meter(1.5)), '1,5 metra');
    expect(format('ru').format(Units.meter(1.5)), '1,5 метра');
  });

  test('rounding and visible zeros affect grammar, never the stored value', () {
    final amount = Units.meter.exact(Rational.parse('1.004'));
    final enUS = labels.lookup('en_US');
    expect(format('en_US').format(amount), '1 meter');
    expect(
      MeasurementFormatter.localized(
        enUS,
        fractionDigits: 1,
        trimZeros: false,
      ).format(amount),
      '1.0 meters',
    );
    expect(amount.magnitude, Rational.parse('1.004'));
    final half = Units.meter.exact(Rational.parse('2.5'));
    expect(
      MeasurementFormatter.localized(
        labels.lookup('ar_SA'),
        fractionDigits: 0,
        rounding: Rounding.halfEven,
      ).format(half),
      'متران',
    );
    expect(
      MeasurementFormatter.localized(
        labels.lookup('ar_SA'),
        fractionDigits: 0,
      ).format(half),
      '٣ أمتار',
    );
    expect(half.magnitude, Rational(BigInt.from(5), BigInt.two));
    final decimal = "1.${'0' * 127}1";
    final exact = Units.meter.exact(Rational.parse(decimal));
    expect(
      MeasurementFormatter.localized(enUS, fractionDigits: 128).format(exact),
      '$decimal meters',
    );
    expect(labels.lookup('ar')!.cardinal(decimal), Cardinal.other);
    expect(
      () => MeasurementFormatter.localized(enUS, fractionDigits: 129),
      throwsRangeError,
    );
    for (final bad in ['1,2', '1e5', '', '1.1.1', 'NaN']) {
      expect(() => enUS!.cardinal(bad), throwsFormatException);
      expect(() => enUS!.number(bad), throwsFormatException);
    }
  });

  test('language cannot select a recipe convention or rewrite identifiers', () {
    for (final (unit, milliliters) in [
      (Units.usCup, '236.5882365'),
      (Units.metricCup, '250'),
      (Units.labelCup, '240'),
    ]) {
      final quantity = unit(1);
      final wire = jsonEncode(quantity);
      for (final tag in ['ar_EG', 'ar_SA', 'en_US', 'he', 'pt_BR', 'pt_PT']) {
        expect(format(tag).format(quantity), isNotEmpty);
        expect(
          quantity.toUnit(Units.milliliter).magnitude,
          Rational.parse(milliliters),
        );
        expect(jsonEncode(quantity), wire);
        expect(quantity.unit, same(unit));
      }
    }
    expect(format('ar_EG').format(Units.labelCup(2)), '٢ label cups');
    expect(
      format('es').format(Units.celsiusInterval(2)),
      '2 celsius intervals',
    );
    expect(format('es').format(Units.celsius(2)), isNot(contains('interval')));
    expect(
      Units.celsius(0).inScale(Units.fahrenheit).magnitude,
      Rational.fromInt(32),
    );
    final parser = MeasurementParser(locale: 'ar_EG');
    expect(success(parser.readAs<Length>('١٫٥ m')), Units.meter(1.5));
    failure(parser.read('1 cup'), MeasurementErrorCode.ambiguousUnit);
    failure(parser.read('3 أمتار'), MeasurementErrorCode.unknownUnit);
  });

  test('custom patterns and legacy labels are scoped and identity safe', () {
    final bundle = Units.gram.scaled(
      id: 'm',
      name: 'bundle',
      multiple: Rational.fromInt(3),
    );
    final french = labels.lookup('fr');
    expect(format('fr').format(bundle(2)), '2 bundles');
    final custom = MeasurementFormatter.localized(
      french,
      pattern: (unit, category, width, tag) {
        if (unit != bundle) return null;
        expect(tag, 'fr');
        expect(width, UnitWidth.long);
        return category == Cardinal.one ? '{0} lot' : '{0} lots';
      },
    );
    expect(custom.format(bundle(1)), '1 lot');
    expect(custom.format(bundle(2)), '2 lots');
    expect(custom.format(Units.meter(2)), '2\u00a0mètres');
    final label = MeasurementFormatter.localized(
      french,
      label: (unit, value, locale) => '$locale ${unit.id} $value',
      pattern: (unit, category, width, tag) => 'hidden',
    );
    expect(label.format(bundle(2.001)), '2 fr m 2');
    expect(
      MeasurementFormatter(
        locale: 'pt_BR',
        display: UnitDisplay.name,
      ).format(Units.gram(2)),
      '2 gramas',
    );
  });
}
