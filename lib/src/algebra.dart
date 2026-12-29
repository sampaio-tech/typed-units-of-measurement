part of '../typed_units_of_measurement.dart';

final class DimensionVector {
  DimensionVector._(Map<Dimension, int> terms)
    : powers = Map.unmodifiable(
        Map.fromEntries(
          terms.entries.where((term) => term.value != 0).toList()..sort(
            (left, right) => left.key.primaryId.compareTo(right.key.primaryId),
          ),
        ),
      ) {
    if (powers.values.any(
      (exponent) => exponent < -1000000 || exponent > 1000000,
    )) {
      throw RangeError('Dimension exponent exceeds supported range');
    }
  }

  final Map<Dimension, int> powers;
  bool get isUnity => powers.isEmpty;

  DimensionVector _combine(DimensionVector other, int sign) {
    final result = {...powers};
    for (final term in other.powers.entries) {
      result[term.key] = (result[term.key] ?? 0) + sign * term.value;
    }
    return DimensionVector._(result);
  }

  DimensionVector operator *(DimensionVector other) => _combine(other, 1);
  DimensionVector operator /(DimensionVector other) => _combine(other, -1);
  DimensionVector power(int exponent) {
    RangeError.checkValueInInterval(exponent, -1000000, 1000000);
    return DimensionVector._(
      powers.map((base, power) => MapEntry(base, power * exponent)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DimensionVector &&
      other.powers.length == powers.length &&
      powers.entries.every((term) => other.powers[term.key] == term.value);
  @override
  int get hashCode => Object.hashAllUnordered(
    powers.entries.map((term) => Object.hash(term.key, term.value)),
  );
  @override
  String toString() => isUnity
      ? '1'
      : powers.entries
            .map(
              (term) => term.value == 1
                  ? term.key.primaryId
                  : '${term.key.primaryId}^${term.value}',
            )
            .join('·');
}

final class DimensionalValue {
  const DimensionalValue._(this.primaryValue, this.vector);
  final Rational primaryValue;
  final DimensionVector vector;

  DimensionalValue multiply(DimensionalValue other) => DimensionalValue._(
    primaryValue * other.primaryValue,
    vector * other.vector,
  );

  MeasurementResult<DimensionalValue> divide(DimensionalValue other) =>
      other.primaryValue == Rational.zero
      ? _failure(MeasurementErrorCode.divisionByZero)
      : Success(
          DimensionalValue._(
            primaryValue / other.primaryValue,
            vector / other.vector,
          ),
        );

  MeasurementResult<DimensionalValue> power(int exponent) {
    if (exponent < -1024 ||
        exponent > 1024 ||
        vector.powers.values.any((term) => (term * exponent).abs() > 1000000)) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    if (exponent < 0 && primaryValue == Rational.zero) {
      return _failure(MeasurementErrorCode.divisionByZero);
    }
    return Success(
      DimensionalValue._(primaryValue.pow(exponent), vector.power(exponent)),
    );
  }

  MeasurementResult<DimensionalValue> squareRoot() {
    if (primaryValue < Rational.zero ||
        vector.powers.values.any((power) => power.isOdd)) {
      return _failure(MeasurementErrorCode.invalidRoot);
    }
    final numerator = _integerRoot(primaryValue.numerator);
    final denominator = _integerRoot(primaryValue.denominator);
    if (numerator * numerator != primaryValue.numerator ||
        denominator * denominator != primaryValue.denominator) {
      return _failure(MeasurementErrorCode.invalidRoot);
    }
    return Success(
      DimensionalValue._(
        Rational(numerator, denominator),
        DimensionVector._(
          vector.powers.map((base, exponent) => MapEntry(base, exponent ~/ 2)),
        ),
      ),
    );
  }

  MeasurementResult<Measurement<Kind>> inUnit<Kind extends Dimension>(
    LinearUnit<Kind> target,
  ) => target.dimension.vector == vector
      ? Success(target.exact(primaryValue / target.factor))
      : _failure(MeasurementErrorCode.incompatibleDimension, target.id);

  static BigInt _integerRoot(BigInt number) {
    if (number <= BigInt.one) return number;
    var estimate = BigInt.one << ((number.bitLength + 1) ~/ 2);
    while (true) {
      final next = (estimate + number ~/ estimate) >> 1;
      if (next >= estimate) return estimate;
      estimate = next;
    }
  }
}

abstract final class Dimensions {
  static Measurement<Area> area(
    Measurement<Length> width,
    Measurement<Length> height,
  ) => Units.squareMeter.exact(width.primaryValue * height.primaryValue);

  static Measurement<Volume> volume(
    Measurement<Area> area,
    Measurement<Length> depth,
  ) => Units.cubicMeter.exact(area.primaryValue * depth.primaryValue);

  static Measurement<Length> distance(
    Measurement<Speed> speed,
    Measurement<Time> time,
  ) => Units.meter.exact(speed.primaryValue * time.primaryValue);

  static MeasurementResult<Measurement<Speed>> speed(
    Measurement<Length> length,
    Measurement<Time> time,
  ) => length
      .divide(time)
      .andThen((result) => result.inUnit(Units.meterPerSecond));

  static MeasurementResult<Measurement<Density>> density(
    Measurement<Mass> mass,
    Measurement<Volume> volume,
  ) => mass
      .divide(volume)
      .andThen((result) => result.inUnit(Units.kilogramPerCubicMeter));

  static Measurement<Energy> energy(
    Measurement<Power> power,
    Measurement<Time> time,
  ) => Units.joule.exact(power.primaryValue * time.primaryValue);
}

final class FoodDensity {
  FoodDensity({required String foodId, required this.density})
    : foodId = _identifier(foodId) {
    if (density.magnitude <= Rational.zero) {
      throw ArgumentError.value(density, 'density');
    }
  }
  final String foodId;
  final Measurement<Density> density;

  MeasurementResult<Measurement<Mass>> massFor(
    String foodId,
    Measurement<Volume> volume,
  ) => this.foodId == foodId
      ? Success(
          Units.kilogram.exact(volume.primaryValue * density.primaryValue),
        )
      : _failure(MeasurementErrorCode.missingContext, foodId);

  MeasurementResult<Measurement<Volume>> volumeFor(
    String foodId,
    Measurement<Mass> mass,
  ) => this.foodId == foodId
      ? Success(
          Units.cubicMeter.exact(mass.primaryValue / density.primaryValue),
        )
      : _failure(MeasurementErrorCode.missingContext, foodId);
}

final class LogarithmicScale<Kind extends Dimension> {
  LogarithmicScale({
    required this.reference,
    required this.multiplier,
    this.base = 10,
  }) {
    if (!base.isFinite ||
        base <= 1 ||
        !multiplier.isFinite ||
        multiplier <= 0 ||
        reference.magnitude <= Rational.zero) {
      throw ArgumentError('Invalid logarithmic scale');
    }
  }

  final Measurement<Kind> reference;
  final double multiplier;
  final double base;

  MeasurementResult<double> read(Measurement<Kind> input) {
    if (input.unit.dimension != reference.unit.dimension) {
      return _failure(MeasurementErrorCode.incompatibleDimension);
    }
    if (input.magnitude <= Rational.zero) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    final reading =
        multiplier *
        math.log((input.primaryValue / reference.primaryValue).toDouble()) /
        math.log(base);
    return reading.isFinite
        ? Success(reading)
        : _failure(MeasurementErrorCode.outOfRange);
  }

  MeasurementResult<Measurement<Kind>> resolve(double reading) {
    if (!reading.isFinite) return _failure(MeasurementErrorCode.outOfRange);
    final ratio = math.pow(base, reading / multiplier);
    return ratio.isFinite && ratio > 0
        ? Success(reference * ratio)
        : _failure(MeasurementErrorCode.outOfRange);
  }
}
