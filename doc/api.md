# Typed API and arithmetic

[README](../README.md) · [Input and errors](input.md) · [Exact values](precision.md) · [Catalog](catalog.md) · [Design](design.md)

The public entry point is `package:typed_units_of_measurement/typed_units_of_measurement.dart`. The package exports `Rational` and the types below. Keep the dimension in your function signatures so Dart can check your calculations.

## Understand the types

| Type | What it represents | Example |
| --- | --- | --- |
| `Dimension` | Sealed family of measurement kinds | `const Mass()`, `const Length()`, `CustomDimension<Scoop>('scoop')` |
| `Unit<Kind>` | A definition in a particular dimension | `LinearUnit<Mass>` or `AffineScale<Temperature>` |
| `Quantity<Kind>` | A value together with its unit | `Measurement<Mass>` or `ScaleReading<Temperature>` |
| `Measurement<Kind>` | A linear quantity, including an interval | `Units.gram(20)`, `Units.celsiusInterval(5)` |
| `ScaleReading<Kind>` | A point relative to a scale origin | `Units.celsius(20)` |
| `UnitContract<Kind, Tag>` | A named boundary that converts into a selected unit | `UnitContract<Mass, StoredGrams>(Units.gram)` |
| `InUnit<Kind, Tag>` | The measurement after binding to that contract | `contract.bind(mass)` |
| `DimensionalValue` | A product with an exact primary value and a `DimensionVector` | `Units.newton(2).multiply(Units.meter(3))` |
| `MeasurementResult<Value>` | A sealed outcome | `Success(:final value)` or `Failure(:final error)` |

`Units.gram` is a definition. Calling `Units.gram(20)` creates a measurement. Calling `Units.gram.exact(Rational.fromInt(1, 3))` preserves a fraction. Both have static type `Measurement<Mass>`.

## Arithmetic

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

Measurement<Kind> total<Kind extends Dimension>(
  LinearUnit<Kind> target,
  Iterable<Measurement<Kind>> amounts,
) => amounts.fold(target.zero, (sum, amount) => sum + amount);

void main() {
  final mass = total<Mass>(Units.gram, [Units.kilogram(1), Units.ounce(2)]);
  assert(mass.unit == Units.gram);
  assert(mass.compareTo(Units.kilogram(1)) > 0);
  assert(mass - Units.ounce(2) == Units.gram(1000));
  assert(mass.times(Rational.fromInt(1, 3)) * 3 == mass);
  assert(Units.gram(1000).hashCode == Units.kilogram(1).hashCode);
}
```

Explicit `<Mass>` pins the type parameter in the generic call. When several arguments have different types, Dart can infer a common supertype. Keep inputs typed and handle heterogeneous collections separately.

| Operation | Result and preconditions |
| --- | --- |
| `left + right`, `left - right` | Same dimension, result in the left unit. |
| `-amount`, `amount * scalar`, `amount / scalar` | Same unit. Use finite scalars, and a nonzero divisor. |
| `amount.times(ratio)` | Exact rational scaling. |
| `amount.dividedBy(scalar)` | Checked scalar division. Handles zero and nonfinite input. |
| `amount.toUnit(target)` | A measurement in the selected compatible linear unit. |
| `compareTo` | Negative, zero or positive after converting to a common unit. |
| `==` and `hashCode` | Based on dimension identity, point versus interval and exact primary value. Compare `unit.id` as well when the selected representation matters. |

`Units.gram.zero` still has a dimension. It differs from `Units.meter.zero`. `Units.one(1)` represents the dimensionless identity.

### Invalid expressions

These expressions intentionally fail static analysis. The [negative usage check](../tool/check_invalid_usage.dart) verifies their diagnostic codes, plus other invalid assignments and operations.

```text
Units.gram(1) + Units.meter(2);
Units.gram(1).toUnit(Units.second);
Units.celsius(5) + Units.celsius(10);
Units.kelvin(5).inScale(Units.kelvinInterval);
Dimensions.area(Units.meter(1), Units.gram(2));
Units.kilogram(1).toUnit(Units.milliliter);
```

### Work with a mixed collection

Use `tryToUnit`, `tryAdd`, `trySubtract` or `trySum` when the selected target or operands can be incompatible. A failed sum reports the offending unit. No entry is silently discarded.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final values = <Quantity<Dimension>>[Units.gram(20), Units.liter(1)];
  final sum = Units.gram.zero.trySum(values);
  switch (sum) {
    case Success(:final value):
      print(value);
    case Failure(:final error):
      assert(error.code == MeasurementErrorCode.incompatibleDimension);
      assert(error.token == 'L');
  }
}
```

Dart's generic types are covariant. Widening a reference to `Measurement<Dimension>` can move a check to runtime. Direct operators on widened or dynamically cast inputs can throw a type or argument error. Use the checked methods for data whose compatibility has yet to be established.

## Require a specific representation

A `Measurement<Mass>` can carry any mass unit. When a persistence adapter must accept grams only, keep one private marker paired with one unit inside the owning library.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

final class _StoredGrams {}

final _grams = UnitContract<Mass, _StoredGrams>(Units.gram);

String _encode(InUnit<Mass, _StoredGrams> bound) =>
    bound.measurement.toJson()['value']!;

String encodeMass(Measurement<Mass> mass) => _encode(_grams.bind(mass));

void main() {
  assert(encodeMass(Units.kilogram(1.5)) == '1500');
}
```

`bind` performs the conversion. A different marker produces an incompatible static type. The owner must preserve the association. Dart cannot prove that two independently constructed contracts with the same marker use the same unit.

## Products and scales

### Choose a named formula when available

| Method on `Dimensions` | Arguments | Output |
| --- | --- | --- |
| `area` | Length × length | Area in m² |
| `volume` | Area × length | Volume in m³ |
| `distance` | Speed × time | Length in m |
| `speed` | Length ÷ time | Result containing speed in m/s |
| `density` | Mass ÷ volume | Result containing density in kg/m³ |
| `energy` | Power × time | Energy in J |

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final Measurement<Area> face = Dimensions.area(
    Units.centimeter(30),
    Units.centimeter(20),
  );
  final capacity = Dimensions.volume(face, Units.centimeter(10));
  assert(capacity == Units.liter(6));

  final speed = Dimensions.speed(Units.kilometer(5), Units.minute(20))
      .map((value) => value.toUnit(Units.kilometerPerHour));
  switch (speed) {
    case Success(:final value):
      assert(value.magnitude == Rational.fromInt(15));
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

### Compose an arbitrary product

Multiplying or dividing linear quantities combines their primary values and dimension exponents. A checked `inUnit` projection recovers a typed measurement. This general route handles relationships beyond the named functions.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final work = Units.newton(2).multiply(Units.meter(3));
  final energy = work.inUnit(Units.joule);
  assert(energy is Success<Measurement<Energy>>);
  assert(work.inUnit(Units.watt) is Failure<Measurement<Power>>);

  final ratio = Units.meter(1).divide(Units.centimeter(50));
  final scalar = ratio.andThen((value) => value.inUnit(Units.one));
  assert(scalar is Success<Measurement<Unity>>);
  final root = Units.centimeter(15).power(2)
      .andThen((square) => square.squareRoot())
      .andThen((length) => length.inUnit(Units.meter));
  assert(root is Success<Measurement<Length>>);
}
```

`dimensional` exposes a measurement's `DimensionalValue`. Its `vector.powers` contains signed integer powers of base dimensions. Products add powers, division subtracts them and equal factors cancel. The empty vector is unity. Angle, count, information and solid angle have distinct nominal identities. Two calculations with the same vector may still have different business meanings. Enforce those distinctions in the consuming domain.

`divide` returns a result for a possible zero denominator. `power` accepts integer exponents from −1024 to +1024. Zero raised to a negative exponent fails. `squareRoot` requires nonnegative values, even vector powers and exact rational roots. See [limits](precision.md#limits-and-approximations).

### Distinguish a temperature from a change

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final ScaleReading<Temperature> start = Units.fahrenheit(32);
  final ScaleReading<Temperature> end = Units.celsius(25);
  final Measurement<Temperature> change = end - start;
  assert(change == Units.fahrenheitInterval(45));
  assert(start.shift(change) == end);
  assert(end.inScale(Units.kelvin).magnitude == Rational.parse('298.15'));
}
```

`inScale` converts a point using both origins. Subtraction returns an interval in the left scale's interval unit. Use `shift` to apply an interval to a point. `AffineScale` can also model a local reference height. Its `interval` and `origin` must have the same dimension. The model accepts mathematical coordinates, including extrapolations. Enforce physical and application limits separately.

### Use an explicit logarithmic reference

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final decibels = LogarithmicScale<Power>(
    reference: Units.milliwatt(1),
    multiplier: 10,
  );
  switch (decibels.read(Units.watt(1))) {
    case Success(:final value):
      assert((value - 30).abs() < 1e-10);
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

`read` computes the multiplier times the logarithm of the ratio to the reference. `resolve` converts a reading back. The default base is ten. The base must be finite and greater than one. The multiplier and reference must be positive. Operations are approximate and return checked failures for invalid domains and nonfinite results.

## Input and persistence

Use the [reader selection table](input.md#select-a-reader) to choose a parser and the [wire contract](precision.md#preserve-the-selected-unit-in-json) for exact round trips. Use `map` for a pure transformation and `andThen` for a fallible step. Match `Success` and `Failure` exhaustively.

## Custom dimensions and catalogs

The [catalog guide](catalog.md) lists all dimension names and ID families, with examples for a measured supplier unit and a new tagged dimension. The [food guide](food.md) covers source-specific kitchen measures.

## Display

See [screen formatting](input.md#format-a-value-for-a-screen) for all five display modes and [rounding](precision.md#round-deliberately) for tie handling, integer conversion and range checks.
