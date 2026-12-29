import 'dart:convert';
import 'package:test/test.dart';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';
import 'support.dart';

void main() {
  final parser = MeasurementParser();

  test(
    'numeric-only fields honor their selected unit and localized decimal input',
    () {
      final reader = MeasurementParser(locale: 'pt-BR');
      final portion = success(reader.readMagnitude(' 125,375 ', Units.gram));
      expect(portion.toUnit(Units.milligram).roundedInt(), 125375);
      final energy = success(reader.readMagnitude('15,005', Units.kilocalorie));
      expect(energy.toUnit(Units.calorie).roundedInt(), 15005);
      expect(
        success(
          MeasurementParser(locale: 'ar_EG').readMagnitude('١٢٫٥', Units.gram),
        ),
        Units.gram(12.5),
      );
      failure(
        reader.readMagnitude('5 kg', Units.gram),
        MeasurementErrorCode.invalidNumber,
      );
      failure(
        reader.readMagnitude('1.005', Units.gram),
        MeasurementErrorCode.invalidNumber,
      );
      failure(
        reader.readMagnitude('1/0', Units.gram),
        MeasurementErrorCode.invalidNumber,
      );
      expect(
        success(
          reader.readAs<Mass>((
            value: '10.5',
            unit: Units.gram.id,
          ), dimension: Units.gram.dimension),
        ),
        Units.gram(10.5),
      );
    },
  );

  test('wire readers require identifiers and retain exact values', () {
    final reader = MeasurementParser(
      locale: 'pt_BR',
      kitchen: KitchenSystem.metric,
    );
    expect(
      success(reader.readWire({'value': '1.25', 'unit': 'kg'})),
      Units.gram(1250),
    );
    failure(
      reader.readWire({'value': '1.25', 'unit': 'cups'}),
      MeasurementErrorCode.unknownUnit,
    );
    failure(
      reader.readWire({'value': 1.25, 'unit': 'kg'}),
      MeasurementErrorCode.invalidStructure,
    );
    failure(
      reader.readWire({'value': '1,25', 'unit': 'kg'}),
      MeasurementErrorCode.invalidNumber,
    );
    expect(
      success(reader.readJsonAs<Mass>('{"unit":"kg","value":"1/3"}')),
      Units.kilogram(1) / 3,
    );
    failure(
      reader.readJsonAs<Length>('{"unit":"kg","value":"1"}'),
      MeasurementErrorCode.incompatibleDimension,
    );
    expect(
      success(
        Units.gram(125.5).roundedInRange(minimum: 0, maximum: 2147483647),
      ),
      126,
    );
    failure(
      Units.gram(3e9).roundedInRange(minimum: 0, maximum: 2147483647),
      MeasurementErrorCode.outOfRange,
    );
  });

  test(
    'nutrition Calories and thermochemical calories cannot silently interchange',
    () {
      expect(success(parser.read('1 Cal')), Units.calorie(1000));
      expect(success(parser.read('1 cal')), Units.joule(4.184));
      expect(success(parser.read('1 Calorie')), Units.kilocalorie(1));
      failure(parser.read('1 calorie'), MeasurementErrorCode.ambiguousUnit);
      expect(
        success(
          MeasurementParser(
            kitchen: KitchenSystem.nutritionLabel,
          ).read('1 calorie'),
        ),
        Units.kilocalorie(1),
      );
    },
  );
  test(
    'typed reads accept decimals, scientific notation, mixed fractions and compact symbols',
    () {
      for (final input in [
        ' 1.5kg ',
        '+1.5 kilograms',
        '1500 g',
        '1.5e+3g',
        '1 1/2 kg',
        '3/2 kg',
        '1500000mg',
      ]) {
        expect(success(parser.readAs<Mass>(input)), Units.gram(1500));
      }
      expect(success(parser.read('-.5 L')), Units.milliliter(-500));
      expect(success(parser.read('-1 1/2 kg')), Units.gram(-1500));
      expect(success(parser.read('1e-3s')), Units.millisecond(1));
      expect(success(parser.readScale<Temperature>('32 °F')), Units.celsius(0));
      failure(
        parser.readAs<Temperature>('32 °F'),
        MeasurementErrorCode.incompatibleScale,
      );
      failure(
        parser.readScale<Temperature>('32 Δ°F'),
        MeasurementErrorCode.incompatibleScale,
      );
      failure(
        parser.readAs<Mass>('1 L'),
        MeasurementErrorCode.incompatibleDimension,
      );
    },
  );

  test(
    'structured adapters and wire decimals are independent of the display locale',
    () {
      final reader = MeasurementParser(locale: 'pt_BR');
      for (final input in <Object>[
        {'value': '1.5', 'unit': 'kg'},
        [1.5, 'kg'],
        (value: '3/2', unit: 'kg'),
        Units.gram(1500),
      ]) {
        expect(success(reader.readAs<Mass>(input)), Units.gram(1500));
      }
      expect(
        success(
          reader.readWith((
            weight: 1500,
          ), (row) => (value: row.weight, unit: 'g')),
        ),
        Units.gram(1500),
      );
      expect(
        success(reader.readJson('{"value":1.5,"unit":"kg"}')),
        Units.gram(1500),
      );
      expect(success(reader.readJson('"1,5 kg"')), Units.gram(1500));
      expect(Units.kilogram(1.5).toJson(), {'value': '1.5', 'unit': 'kg'});
      expect((Units.gram(1) / 3).toJson()['value'], '1/3');
      expect(
        success(reader.readJson(jsonEncode(Units.gram(1) / 3))),
        Units.gram(1) / 3,
      );
    },
  );

  test('malformed, oversized and non-finite inputs return typed failures', () {
    failure(parser.readJson('{'), MeasurementErrorCode.invalidJson);
    for (final input in <Object?>[
      null,
      true,
      12,
      [],
      [1],
      {'unit': 'lb'},
      {'value': 1, 'unit': 42},
      (1, 2),
      {1: 'g'},
    ]) {
      failure(parser.read(input), MeasurementErrorCode.invalidStructure);
    }
    for (final value in <Object?>[
      true,
      double.nan,
      double.infinity,
      null,
      'NaN',
      '1/0',
      '1.5.7',
      '1e99999999999999999999',
      '1,4',
      '0x1',
      '1e1000000',
    ]) {
      failure(parser.read([value, 'm']), MeasurementErrorCode.invalidNumber);
    }
    for (final text in [
      '',
      'kg',
      '1.2.3 kg',
      '1,4 kg',
      '1/0 kg',
      '1e99999 g',
      '- kg',
      '3/ kg',
    ]) {
      failure(parser.read(text), MeasurementErrorCode.invalidNumber);
    }
    failure(parser.read('1'), MeasurementErrorCode.missingUnit);
    failure(parser.read('1 scoopful'), MeasurementErrorCode.unknownUnit);
    failure(parser.read('1 kg extra'), MeasurementErrorCode.unknownUnit);
    failure(parser.read('1' * 4097), MeasurementErrorCode.outOfRange);
    failure(parser.readJson(' ' * 8193), MeasurementErrorCode.outOfRange);
  });

  test('unqualified kitchen tokens require an explicit convention', () {
    for (final token in [
      'cup',
      'cups',
      'xícara',
      'tsp',
      'fl oz',
      'tablespoons',
      'gallon',
      'pints',
    ]) {
      final result = parser.read('1 $token');
      failure(result, MeasurementErrorCode.ambiguousUnit);
      if (result case Failure(:final error)) {
        expect(error.candidates.length, greaterThan(1));
      }
    }
    expect(
      success(
        MeasurementParser(kitchen: KitchenSystem.metric).read('1 1/2 cups'),
      ),
      Units.milliliter(375),
    );
    expect(
      success(
        MeasurementParser(kitchen: KitchenSystem.nutritionLabel).read('2 cups'),
      ),
      Units.milliliter(480),
    );
    expect(
      success(
        MeasurementParser(kitchen: KitchenSystem.usCustomary).read('2 cups'),
      ),
      Units.usPint(1),
    );
    expect(
      success(
        MeasurementParser(kitchen: KitchenSystem.australian).read('1 tbsp'),
      ),
      Units.milliliter(20),
    );
    expect(
      success(
        MeasurementParser(kitchen: KitchenSystem.imperial).read('1 fl oz'),
      ),
      Units.imperialFluidOunce(1),
    );
    failure(
      MeasurementParser(kitchen: KitchenSystem.imperial).read('1 cup'),
      MeasurementErrorCode.ambiguousUnit,
    );
  });

  test('exact rounding including ties and trailing zeros', () {
    expect(Units.gram(2.5).roundedInt(Rounding.halfEven), 2);
    expect(Units.gram(-3.5).roundedInt(Rounding.halfEven), -4);
    expect(Units.gram(-2.5).roundedInt(), -3);
    expect(Units.gram(-2.1).roundedInt(Rounding.floor), -3);
    expect(Units.gram(-2.1).roundedInt(Rounding.ceiling), -2);
    expect(Units.gram(-2.9).roundedInt(Rounding.truncate), -2);
    expect(MeasurementFormatter().format(Units.gram(1.005)), '1.01 g');
    expect(
      MeasurementFormatter(trimZeros: false).format(Units.gram(-0.001)),
      '0.00 g',
    );
    expect(
      MeasurementFormatter(display: UnitDisplay.compact).format(Units.gram(10)),
      '10g',
    );
    expect(
      MeasurementFormatter(
        display: UnitDisplay.numberOnly,
      ).format(Units.gram(10)),
      '10',
    );
    expect(
      MeasurementFormatter(display: UnitDisplay.name).format(Units.foot(2)),
      '2 feet',
    );
    expect(
      MeasurementFormatter(
        display: UnitDisplay.name,
        locale: 'pt_BR',
      ).format(Units.gram(1.001)),
      '1 grama',
    );
    expect(
      MeasurementFormatter(
        display: UnitDisplay.name,
        label: (unit, value, locale) => 'custom',
      ).format(Units.gram(2)),
      '2 custom',
    );
  });

  test(
    'grouping is opt-in and strict, including secondary groups and localized digits',
    () {
      for (final locale in [
        'en_US',
        'pt_BR',
        'de_DE',
        'fr_FR',
        'hi_IN',
        'ar_EG',
        'fa_IR',
      ]) {
        final formatter = MeasurementFormatter(locale: locale, grouping: true);
        final reader = MeasurementParser(locale: locale, grouping: true);
        final measurement = Units.gram(-12345678.25);
        final text = formatter.format(measurement);
        expect(success(reader.readAs<Mass>(text)), measurement, reason: locale);
      }
      final grouped = MeasurementParser(grouping: true);
      failure(grouped.read('1,23,456 kg'), MeasurementErrorCode.invalidNumber);
      expect(
        MeasurementFormatter(
          locale: 'pt_BR',
          grouping: true,
        ).format(Units.gram(1234.5)),
        '1.234,5 g',
      );
      expect(
        success(MeasurementParser(locale: 'pt_BR').read('1,5 quilogramas')),
        Units.gram(1500),
      );
    },
  );
}
