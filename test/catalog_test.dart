import 'dart:convert';
import 'dart:io';
import 'package:test/test.dart';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';
import 'support.dart';

final class Batch {}

final class OtherBatch {}

void main() {
  final parser = MeasurementParser();
  final catalog = parser.catalog;

  test('independent reference pairs and defining ratios', () {
    final fixtures =
        jsonDecode(File('test/fixtures/conversions.json').readAsStringSync())
            as List<Object?>;
    for (final fixture in fixtures) {
      if (fixture case [String input, String target, String expected]) {
        final source = success(parser.readAs<Dimension>(input));
        final result = source.tryToUnit(catalog.byId(target)!);
        if (expected == 'incompatible') {
          failure(result, MeasurementErrorCode.incompatibleDimension);
        } else {
          expect(
            success(result).magnitude,
            Rational.parse(expected),
            reason: '$fixture',
          );
        }
      } else {
        fail('Invalid fixture $fixture');
      }
    }
  });

  test(
    'every standard unit resolves, has a primary unit, and retains its original representation across JSON',
    () {
      expect(catalog.units.length, greaterThan(900));
      for (final unit in catalog.units) {
        expect(unit.factor, greaterThan(Rational.zero));
        final primary = success(catalog.primaryFor(unit.dimension));
        expect(primary.factor, Rational.one);
        for (final token in [
          unit.id,
          unit.symbol,
          unit.name,
          unit.plural,
          ...unit.aliases,
        ]) {
          expect(success(catalog.resolve(token)), same(unit), reason: token);
        }
        final quantity = unit.exact(Rational.fromInt(-5, 7));
        final restored = success(parser.readJson(jsonEncode(quantity)));
        expect(restored, quantity);
        expect(restored.unit, same(unit));
        expect(restored.magnitude, quantity.magnitude);
        expect(success(parser.read(quantity.toString())), quantity);
        if (quantity case Measurement<Dimension> linear) {
          final normalized = success(linear.tryToUnit(primary));
          expect(
            success(normalized.tryToUnit(unit)).magnitude,
            quantity.magnitude,
          );
        }
      }
    },
  );

  test('all SI exponents and squared and cubed prefix powers', () {
    const exponents = [
      -30,
      -27,
      -24,
      -21,
      -18,
      -15,
      -12,
      -9,
      -6,
      -3,
      -2,
      -1,
      1,
      2,
      3,
      6,
      9,
      12,
      15,
      18,
      21,
      24,
      27,
      30,
    ];
    expect(SiPrefix.values.map((prefix) => prefix.exponent), exponents);
    for (final prefix in SiPrefix.values) {
      for (final (symbol, power) in [('m', 1), ('m²', 2), ('m³', 3)]) {
        final unit = catalog.byId('${prefix.symbol}$symbol')!;
        expect(unit.factor, Rational.parse('1e${prefix.exponent * power}'));
      }
    }
    expect(success(parser.readAs<Length>('1 Qm')).unit.id, 'Qm');
    expect(success(parser.readAs<Mass>('1 mg')), Units.kilogram(0.000001));
    expect(success(parser.readAs<Mass>('1 Mg')), Units.tonne(1));
    expect(success(parser.readAs<Mass>('7 mcg')), Units.microgram(7));
    expect(success(parser.readAs<Mass>('7 μg')), Units.microgram(7));
  });

  test(
    'custom dimensions and aliases are immutable and scoped to one catalog',
    () {
      final dimension = CustomDimension<Batch>('scoop');
      final aliases = ['cup', 'cups'];
      final scoop = LinearUnit(
        dimension: dimension,
        id: 'scoop',
        name: 'scoop',
        factor: Rational.one,
        aliases: aliases,
      );
      aliases.clear();
      final carton = scoop.scaled(
        id: 'carton',
        name: 'carton',
        multiple: Rational.fromInt(8),
      );
      final custom = success(catalog.adding([scoop, carton]));
      final reader = MeasurementParser(catalog: custom);
      final cups = success(
        reader.readAs<CustomDimension<Batch>>('2 cups', dimension: dimension),
      );
      expect(cups.toUnit(carton).value, 0.25);
      failure(
        cups.tryToUnit(Units.metricCup),
        MeasurementErrorCode.incompatibleDimension,
      );
      failure(parser.read('2 cups'), MeasurementErrorCode.ambiguousUnit);
      failure(
        reader.readAs<CustomDimension<Batch>>(
          '1 scoop',
          dimension: CustomDimension<Batch>('another'),
        ),
        MeasurementErrorCode.incompatibleDimension,
      );
      failure(
        reader.readAs<CustomDimension<OtherBatch>>('1 scoop'),
        MeasurementErrorCode.incompatibleDimension,
      );
      expect(() => scoop.aliases.add('container'), throwsUnsupportedError);
      expect(success(reader.readJson(jsonEncode(cups))), cups);
    },
  );

  test(
    'catalog collisions fail atomically and nonconstant dimensions compare by value',
    () {
      final local = LinearUnit(
        dimension: Mass(),
        id: 'local',
        name: 'local mass',
        factor: Rational.fromInt(2),
      );
      expect(local(3), Units.kilogram(6));
      expect(catalog.unitsFor(Mass()), contains(Units.pound));
      expect(
        catalog.unitsFor(const Mass(), system: UnitSystem.metric),
        isNot(contains(Units.pound)),
      );
      failure(
        catalog.adding([local, Units.gram]),
        MeasurementErrorCode.conflictingDefinition,
      );
      expect(catalog.byId('local'), isNull);
      final bad = Units.gram.scaled(
        id: 'local',
        name: 'sample',
        multiple: Rational.one,
        aliases: ['m'],
      );
      failure(
        catalog.adding([bad]),
        MeasurementErrorCode.conflictingDefinition,
      );
      expect(
        () => Units.gram.scaled(
          id: 'z',
          name: 'invalid',
          multiple: Rational.zero,
        ),
        throwsArgumentError,
      );
      expect(
        () => LinearUnit<Dimension>(
          dimension: const Mass(),
          id: 'fake',
          name: 'fake',
          factor: Rational.one,
        ),
        throwsArgumentError,
      );
    },
  );
}
