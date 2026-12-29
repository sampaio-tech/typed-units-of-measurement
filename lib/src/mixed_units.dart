part of '../typed_units_of_measurement.dart';

final class MixedUnits<Kind extends Dimension> {
  MixedUnits(this.major, this.minor) : radix = major.factor / minor.factor {
    _requireSame(major.dimension, minor.dimension);
    if (!radix.isInteger || radix <= Rational.one) {
      throw ArgumentError(
        'A whole number of minor units must fit in a major unit',
      );
    }
  }

  static final feetAndInches = MixedUnits(Units.foot, Units.inch);
  static final stonesAndPounds = MixedUnits(Units.stone, Units.pound);
  static final poundsAndOunces = MixedUnits(Units.pound, Units.ounce);
  static final hoursAndMinutes = MixedUnits(Units.hour, Units.minute);
  final LinearUnit<Kind> major;
  final LinearUnit<Kind> minor;
  final Rational radix;

  MeasurementResult<Measurement<Kind>> combine(int whole, num remainder) {
    if (whole < 0 ||
        !remainder.isFinite ||
        remainder < 0 ||
        _number(remainder) >= radix) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    return Success(major(whole) + minor(remainder));
  }

  MeasurementResult<({Measurement<Kind> whole, Measurement<Kind> remainder})>
  split(
    Measurement<Kind> value, {
    int? fractionDigits,
    Rounding rounding = Rounding.halfAwayFromZero,
  }) {
    if (value.unit.dimension != major.dimension) {
      return _failure(MeasurementErrorCode.incompatibleDimension);
    }
    if (value.magnitude < Rational.zero ||
        (fractionDigits != null &&
            (fractionDigits < 0 || fractionDigits > 128))) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    final raw = value.toUnit(minor).magnitude;
    final total = fractionDigits == null
        ? raw
        : Rational.parse(_fixed(raw, fractionDigits, rounding, true));
    final whole = Rational(total ~/ radix);
    return Success((
      whole: major.exact(whole),
      remainder: minor.exact(total - whole * radix),
    ));
  }
}
