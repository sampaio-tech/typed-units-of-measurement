import 'package:test/test.dart';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';
import 'support.dart';

final class StoredGrams {}

void main() {
  test(
    'exact arithmetic preserves the left unit, quantity equality and hashing',
    () {
      final amount = Units.kilogram(1) - Units.gram(250);
      expect(amount.unit, same(Units.kilogram));
      expect(amount, Units.gram(750));
      expect(amount.hashCode, Units.gram(750).hashCode);
      expect(amount.compareTo(Units.milligram(750001)), isNegative);
      expect(Units.gram(0.1) + Units.gram(0.2), Units.gram(0.3));
      expect((amount / 3) * 3, amount);
      expect(Units.meter.zero, isNot(Units.gram.zero));
      expect(Units.meter(1), isNot(Units.gram(1)));
      expect(
        Units.meter(1).toUnit(Units.inch).toUnit(Units.meter),
        Units.meter(1),
      );
      expect(
        UnitContract<Mass, StoredGrams>(Units.gram).bind(amount).magnitude,
        Rational.fromInt(750),
      );
    },
  );

  test('heterogeneous inputs fail instead of dropping any term', () {
    final Measurement<Dimension> widened = Units.gram(1);
    failure(
      widened.tryAdd(Units.meter(1)),
      MeasurementErrorCode.incompatibleDimension,
    );
    failure(
      widened.trySubtract(Units.meter(1)),
      MeasurementErrorCode.incompatibleDimension,
    );
    failure(
      widened.trySum([Units.gram(2), Units.item(1)]),
      MeasurementErrorCode.incompatibleDimension,
    );
    expect(
      success(widened.trySum([Units.gram(2), Units.kilogram(1)])),
      Units.gram(1003),
    );
    failure(
      widened.tryToUnit(Units.meter),
      MeasurementErrorCode.incompatibleDimension,
    );
    failure(widened.dividedBy(0), MeasurementErrorCode.divisionByZero);
    failure(
      widened.dividedBy(double.infinity),
      MeasurementErrorCode.invalidNumber,
    );
    expect(() => Units.gram(double.nan), throwsArgumentError);
    expect(
      () => Units.gram.exact(Rational.parse('1e100')).roundedInt(),
      throwsRangeError,
    );
  });

  test('affine readings distinguish origins, points, and intervals', () {
    expect(
      Units.fahrenheit(32).inScale(Units.celsius).magnitude,
      Rational.zero,
    );
    expect(Units.celsius(100).inScale(Units.fahrenheit).value, 212);
    expect(Units.celsius(-40), Units.fahrenheit(-40));
    expect(Units.celsius(-273.15), Units.kelvin(0));
    expect(Units.rankine(491.67), Units.celsius(0));
    expect(Units.celsius(0), isNot(Units.kelvinInterval(273.15)));
    expect(
      Units.celsius(5) - Units.fahrenheit(32),
      Units.fahrenheitInterval(9),
    );
    expect(
      Units.fahrenheit(32).shift(Units.kelvinInterval(10)),
      Units.fahrenheit(50),
    );
    final elevation = AffineScale(
      interval: Units.foot,
      origin: Units.meter(100),
      id: 'elev',
      name: 'local elevation',
    );
    final absolute = AffineScale(
      interval: Units.meter,
      origin: Units.meter.zero,
      id: 'absolute',
      name: 'absolute elevation',
    );
    expect(elevation(10).inScale(absolute).value, 103.048);
  });

  test(
    'canonical exponents commute, cancel, associate, and keep nominal dimensions separate',
    () {
      final length = Units.meter(2).dimensional;
      final time = Units.second(3).dimensional;
      final mass = Units.gram(5).dimensional;
      final first = length.multiply(time).multiply(mass);
      final second = mass.multiply(time.multiply(length));
      expect(first.vector, second.vector);
      expect(first.vector.hashCode, second.vector.hashCode);
      expect(first.vector.toString(), second.vector.toString());
      expect(success(first.divide(second)).vector.isUnity, isTrue);
      expect(success(length.power(0)).primaryValue, Rational.one);
      final speed = length.multiply(success(time.power(-1)));
      expect(success(speed.inUnit(Units.kilometerPerHour)).value, 2.4);
      failure(
        speed.inUnit(Units.kilogram),
        MeasurementErrorCode.incompatibleDimension,
      );
      failure(
        success(length.divide(length)).inUnit(Units.radian),
        MeasurementErrorCode.incompatibleDimension,
      );
      failure(
        length.divide(Units.second.zero.dimensional),
        MeasurementErrorCode.divisionByZero,
      );
      failure(Units.gram.zero.power(-2), MeasurementErrorCode.divisionByZero);
      failure(length.power(1025), MeasurementErrorCode.outOfRange);
      expect(() => length.vector.powers.clear(), throwsUnsupportedError);
    },
  );

  test('roots require even dimension powers and an exact rational result', () {
    final square = success(Units.centimeter(15).power(2));
    expect(
      success(success(square.squareRoot()).inUnit(Units.meter)),
      Units.centimeter(15),
    );
    for (final input in [
      Units.meter(4),
      Units.squareMeter(2),
      Units.squareMeter(-1),
    ]) {
      failure(input.dimensional.squareRoot(), MeasurementErrorCode.invalidRoot);
    }
  });

  test('named dimension functions compute typed results', () {
    final area = Dimensions.area(Units.meter(1.2), Units.centimeter(50));
    expect(area, Units.squareMeter(0.6));
    expect(Dimensions.volume(area, Units.millimeter(10)), Units.liter(6));
    expect(
      Dimensions.distance(Units.kilometerPerHour(72), Units.second(5)),
      Units.meter(100),
    );
    expect(
      success(Dimensions.speed(Units.mile(1), Units.minute(2))),
      Units.milePerHour(30),
    );
    expect(
      Dimensions.energy(Units.kilowatt(1), Units.minute(60)),
      Units.kilowattHour(1),
    );
    expect(
      success(Units.newton(2).multiply(Units.meter(3)).inUnit(Units.joule)),
      Units.joule(6),
    );
    failure(
      Dimensions.speed(Units.meter(1), Units.second.zero),
      MeasurementErrorCode.divisionByZero,
    );
  });

  test('density is measured and scoped by food identity', () {
    final density = success(
      Dimensions.density(Units.gram(240), Units.milliliter(300)),
    );
    final food = FoodDensity(foodId: 'fixture-a', density: density);
    final mass = success(food.massFor('fixture-a', Units.metricCup(1)));
    expect(mass, Units.gram(200));
    expect(success(food.volumeFor('fixture-a', mass)), Units.metricCup(1));
    failure(
      food.massFor('fixture-b', Units.metricCup(1)),
      MeasurementErrorCode.missingContext,
    );
    expect(
      () => FoodDensity(foodId: 'bad', density: Units.gramPerLiter.zero),
      throwsArgumentError,
    );
  });

  test('nonlinear scales have a positive domain and an explicit reference', () {
    final scale = LogarithmicScale(
      reference: Units.milliwatt(1),
      multiplier: 10,
    );
    expect(success(scale.read(Units.watt(1))), closeTo(30, 1e-12));
    expect(success(scale.resolve(30)), Units.watt(1));
    failure(scale.read(Units.watt.zero), MeasurementErrorCode.outOfRange);
    failure(scale.resolve(double.nan), MeasurementErrorCode.outOfRange);
  });

  test('mixed units round before splitting and carry into the next unit', () {
    final picker = MixedUnits.feetAndInches;
    expect(
      success(picker.combine(3, 4)).toUnit(Units.centimeter).roundedInt(),
      102,
    );
    final parts = success(picker.split(Units.inch(47.999), fractionDigits: 0));
    expect(parts.whole, Units.foot(4));
    expect(parts.remainder, Units.inch.zero);
    final exact = success(
      MixedUnits.stonesAndPounds.split(Units.kilogram(8.25)),
    );
    expect(exact.whole + exact.remainder, Units.kilogram(8.25));
    failure(picker.combine(3, 12), MeasurementErrorCode.outOfRange);
    failure(picker.split(Units.foot(-1)), MeasurementErrorCode.outOfRange);
  });
}
