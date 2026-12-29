part of '../typed_units_of_measurement.dart';

enum Rounding { halfAwayFromZero, halfEven, floor, ceiling, truncate }

enum UnitSystem {
  metric,
  usCustomary,
  imperial,
  nutritionLabel,
  australian,
  other,
}

final _controlCharacters = RegExp(r'[\x00-\x1F]');

String _identifier(String text) {
  if (text.isEmpty ||
      text != text.trim() ||
      text.length > 128 ||
      text.contains(_controlCharacters)) {
    throw ArgumentError.value(text, 'identifier');
  }
  return text;
}

Rational _number(num value) {
  if (!value.isFinite) throw ArgumentError.value(value, 'value');
  return value is int
      ? Rational.fromInt(value)
      : Rational.parse(value.toString());
}

BigInt _round(Rational value, Rounding rounding) {
  final whole = value.truncate();
  final remainder = value.numerator.abs().remainder(value.denominator);
  final comparison = (remainder * BigInt.two).compareTo(value.denominator);
  return switch (rounding) {
    Rounding.floor => value.floor(),
    Rounding.ceiling => value.ceil(),
    Rounding.truncate => whole,
    Rounding.halfEven when comparison == 0 && whole.isEven => whole,
    Rounding.halfEven || Rounding.halfAwayFromZero =>
      comparison < 0 ? whole : whole + BigInt.from(value.signum),
  };
}

String _wireNumber(Rational value) {
  if (value.isInteger) return value.toString();
  var remaining = value.denominator;
  var digits = 0;
  while (remaining != BigInt.one && digits < 128) {
    final factor = remaining.gcd(BigInt.from(10));
    if (factor == BigInt.one) return value.toString();
    remaining ~/= factor;
    digits++;
  }
  if (remaining != BigInt.one) return value.toString();
  return _fixed(value, digits, Rounding.truncate, false);
}

sealed class Unit<Kind extends Dimension> {
  Unit._(
    this.dimension,
    String identifier,
    this.symbol,
    this.name,
    this.plural,
    this.factor,
    Iterable<String> aliases,
    this.system,
  ) : id = _identifier(identifier),
      aliases = List.unmodifiable(aliases.map(_identifier)) {
    _identifier(symbol);
    _identifier(name);
    _identifier(plural);
    if (factor <= Rational.zero) throw ArgumentError.value(factor, 'factor');
  }

  final Kind dimension;
  final String id;
  final String symbol;
  final String name;
  final String plural;
  final Rational factor;
  final List<String> aliases;
  final UnitSystem system;

  Quantity<Kind> exact(Rational magnitude);
  Quantity<Kind> call(num magnitude) => exact(_number(magnitude));

  @override
  String toString() => symbol;
}

final class LinearUnit<Kind extends Dimension> extends Unit<Kind> {
  LinearUnit({
    required Kind dimension,
    required String id,
    String? symbol,
    required String name,
    String? plural,
    required Rational factor,
    Iterable<String> aliases = const [],
    UnitSystem system = UnitSystem.other,
  }) : super._(
         dimension,
         id,
         symbol ?? id,
         name,
         plural ?? '${name}s',
         factor,
         aliases,
         system,
       ) {
    if (dimension.runtimeType != Kind) {
      throw ArgumentError('Use the concrete dimension type');
    }
    if (id == dimension.primaryId && factor != Rational.one) {
      throw ArgumentError('Primary factor must equal one');
    }
  }

  @override
  Measurement<Kind> call(num magnitude) => exact(_number(magnitude));
  @override
  Measurement<Kind> exact(Rational magnitude) => Measurement._(magnitude, this);
  Measurement<Kind> get zero => exact(Rational.zero);

  LinearUnit<Kind> scaled({
    required String id,
    String? symbol,
    required String name,
    String? plural,
    required Rational multiple,
    Iterable<String> aliases = const [],
    UnitSystem? system,
  }) => LinearUnit<Kind>(
    dimension: dimension,
    id: id,
    symbol: symbol,
    name: name,
    plural: plural,
    factor: factor * multiple,
    aliases: aliases,
    system: system ?? this.system,
  );
}

final class AffineScale<Kind extends Dimension> extends Unit<Kind> {
  AffineScale({
    required this.interval,
    required this.origin,
    required String id,
    String? symbol,
    required String name,
    String? plural,
    Iterable<String> aliases = const [],
  }) : super._(
         interval.dimension,
         id,
         symbol ?? id,
         name,
         plural ?? name,
         interval.factor,
         aliases,
         interval.system,
       ) {
    _requireSame(interval.dimension, origin.unit.dimension);
  }

  final LinearUnit<Kind> interval;
  final Measurement<Kind> origin;

  @override
  ScaleReading<Kind> call(num magnitude) => exact(_number(magnitude));
  @override
  ScaleReading<Kind> exact(Rational magnitude) =>
      ScaleReading._(magnitude, this);
}

void _requireSame(Dimension expected, Dimension actual) {
  if (expected != actual) throw ArgumentError('Incompatible dimensions');
}

sealed class Quantity<Kind extends Dimension> {
  const Quantity._(this.magnitude);
  final Rational magnitude;
  Unit<Kind> get unit;
  Rational get primaryValue;

  double get value {
    final approximation = magnitude.toDouble();
    if (!approximation.isFinite ||
        (approximation == 0 && magnitude != Rational.zero)) {
      throw RangeError(
        'Magnitude cannot be represented as a finite non-underflowing double',
      );
    }
    return approximation;
  }

  BigInt rounded([Rounding rounding = Rounding.halfAwayFromZero]) =>
      _round(magnitude, rounding);
  int roundedInt([Rounding rounding = Rounding.halfAwayFromZero]) {
    final integer = rounded(rounding);
    if (!integer.isValidInt) {
      throw RangeError('Magnitude exceeds the integer range');
    }
    return integer.toInt();
  }

  MeasurementResult<int> roundedInRange({
    required int minimum,
    required int maximum,
    Rounding rounding = Rounding.halfAwayFromZero,
  }) {
    final integer = rounded(rounding);
    if (integer < BigInt.from(minimum) || integer > BigInt.from(maximum)) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    return Success(integer.toInt());
  }

  Map<String, String> toJson() => {
    'value': _wireNumber(magnitude),
    'unit': unit.id,
  };

  @override
  String toString() => '${_wireNumber(magnitude)} ${unit.symbol}';

  @override
  bool operator ==(Object other) =>
      other is Quantity<Dimension> &&
      (this is ScaleReading<Dimension>) == (other is ScaleReading<Dimension>) &&
      unit.dimension == other.unit.dimension &&
      primaryValue == other.primaryValue;
  @override
  int get hashCode => Object.hash(
    this is ScaleReading<Dimension>,
    unit.dimension,
    primaryValue,
  );
}

final class Measurement<Kind extends Dimension> extends Quantity<Kind>
    implements Comparable<Measurement<Kind>> {
  const Measurement._(super.magnitude, this.unit) : super._();
  @override
  final LinearUnit<Kind> unit;
  @override
  Rational get primaryValue => magnitude * unit.factor;

  Measurement<Kind> toUnit(LinearUnit<Kind> target) {
    if (identical(unit, target)) return this;
    _requireSame(unit.dimension, target.dimension);
    return target.exact(primaryValue / target.factor);
  }

  MeasurementResult<Measurement<Kind>> tryToUnit(Unit<Dimension> target) =>
      switch (target) {
        LinearUnit<Kind>() when target.dimension == unit.dimension => Success(
          toUnit(target),
        ),
        _ => _failure(MeasurementErrorCode.incompatibleDimension, target.id),
      };

  MeasurementResult<Measurement<Kind>> tryAdd(Quantity<Dimension> other) =>
      switch (other) {
        Measurement<Kind>() when other.unit.dimension == unit.dimension =>
          Success(this + other),
        _ => _failure(
          MeasurementErrorCode.incompatibleDimension,
          other.unit.id,
        ),
      };

  MeasurementResult<Measurement<Kind>> trySubtract(Quantity<Dimension> other) =>
      switch (other) {
        Measurement<Kind>() when other.unit.dimension == unit.dimension =>
          Success(this - other),
        _ => _failure(
          MeasurementErrorCode.incompatibleDimension,
          other.unit.id,
        ),
      };

  MeasurementResult<Measurement<Kind>> trySum(
    Iterable<Quantity<Dimension>> terms,
  ) {
    var sum = this;
    for (final term in terms) {
      switch (sum.tryAdd(term)) {
        case Success(:final value):
          sum = value;
        case Failure():
          return _failure(
            MeasurementErrorCode.incompatibleDimension,
            term.unit.id,
          );
      }
    }
    return Success(sum);
  }

  MeasurementResult<Measurement<Kind>> dividedBy(num scalar) {
    if (!scalar.isFinite) return _failure(MeasurementErrorCode.invalidNumber);
    return scalar == 0
        ? _failure(MeasurementErrorCode.divisionByZero)
        : Success(this / scalar);
  }

  Measurement<Kind> operator +(Measurement<Kind> other) =>
      unit.exact(magnitude + other.toUnit(unit).magnitude);
  Measurement<Kind> operator -(Measurement<Kind> other) =>
      unit.exact(magnitude - other.toUnit(unit).magnitude);
  Measurement<Kind> operator -() => unit.exact(-magnitude);
  Measurement<Kind> operator *(num scalar) => times(_number(scalar));
  Measurement<Kind> operator /(num scalar) => times(_number(scalar).inverse);
  Measurement<Kind> times(Rational scalar) => unit.exact(magnitude * scalar);

  @override
  int compareTo(Measurement<Kind> other) =>
      magnitude.compareTo(other.toUnit(unit).magnitude);

  DimensionalValue get dimensional =>
      DimensionalValue._(primaryValue, unit.dimension.vector);
  DimensionalValue multiply(Measurement<Dimension> other) =>
      dimensional.multiply(other.dimensional);
  MeasurementResult<DimensionalValue> divide(Measurement<Dimension> other) =>
      dimensional.divide(other.dimensional);
  MeasurementResult<DimensionalValue> power(int exponent) =>
      dimensional.power(exponent);
}

final class ScaleReading<Kind extends Dimension> extends Quantity<Kind>
    implements Comparable<ScaleReading<Kind>> {
  const ScaleReading._(super.magnitude, this.unit) : super._();
  @override
  final AffineScale<Kind> unit;
  @override
  Rational get primaryValue =>
      magnitude * unit.factor + unit.origin.primaryValue;

  ScaleReading<Kind> inScale(AffineScale<Kind> target) {
    _requireSame(unit.dimension, target.dimension);
    return target.exact(
      (primaryValue - target.origin.primaryValue) / target.factor,
    );
  }

  Measurement<Kind> operator -(ScaleReading<Kind> other) =>
      unit.interval.exact(magnitude - other.inScale(unit).magnitude);

  ScaleReading<Kind> shift(Measurement<Kind> interval) =>
      unit.exact(magnitude + interval.toUnit(unit.interval).magnitude);

  @override
  int compareTo(ScaleReading<Kind> other) =>
      magnitude.compareTo(other.inScale(unit).magnitude);
}

final class UnitContract<Kind extends Dimension, Tag extends Object> {
  const UnitContract(this.unit);
  final LinearUnit<Kind> unit;
  InUnit<Kind, Tag> bind(Measurement<Kind> input) =>
      InUnit._(input.toUnit(unit));
}

final class InUnit<Kind extends Dimension, Tag extends Object> {
  const InUnit._(this.measurement);
  final Measurement<Kind> measurement;
  Rational get magnitude => measurement.magnitude;
}
