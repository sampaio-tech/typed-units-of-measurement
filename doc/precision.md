# Precision, rounding and wire format

[Start here](../README.md) · [Parsing and errors](input.md) · [Storage and display preferences](application-integration.md)

Use the exact value for arithmetic, a formatted string for people and a documented transport type for storage. These representations have different limits.

## Choose an input representation

| Source | Recommended construction | What survives |
| --- | --- | --- |
| An integer already representable in Dart | `Units.gram(25)` | The integer value |
| Trusted decimal or scientific text | `Units.gram.exact(Rational.parse('1.25e-7'))` | The decimal value, including digits beyond double precision |
| A ratio of integers | `Units.gram.exact(Rational.fromInt(1, 3))` | The exact quotient |
| An integer beyond machine range | `Units.gram.exact(Rational(BigInt.parse('1234567890123456789012345')))` | An arbitrary-size integer |
| Untrusted or localized text | `MeasurementParser(locale: 'pt_BR').readAs<Mass>('1,25 g')` | A checked value or a typed error |
| A finite `double` | `Units.gram(0.1)` | Dart's decimal string representation of the supplied double |

`Rational` is re-exported by the package. Its numerator and positive denominator are `BigInt` values in reduced form. `magnitude` uses the selected unit, while `primaryValue` uses the dimension's reference unit. A rational stores the numerical value. Formatting details such as trailing zeros, the original exponent spelling and significant figures require separate metadata.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final amount = Units.gram.exact(Rational.parse('9007199254740993.125'));
  final third = amount / 3;
  assert(third * 3 == amount);
  assert(amount.magnitude.denominator == BigInt.from(8));
  assert(amount.toUnit(Units.milligram).rounded() ==
      BigInt.parse('9007199254740993125'));

  final exactSum = Units.gram(0.1) + Units.gram(0.2);
  final alreadyRounded = Units.gram(0.1 + 0.2);
  assert(exactSum == Units.gram(0.3));
  assert(alreadyRounded != exactSum);
  print(amount.toJson()['value']);
}
```

The program prints `9007199254740993.125`. In the second sum, binary floating-point addition happened before the constructor ran. Avoid `double.parse`, `.value`, `magnitude.toDouble()` and numeric JSON fields on paths that require every decimal digit. Direct `Rational.parse` is for trusted decimal literals. Pass `'1/3 g'` to the measurement parser or use a rational constructor for a fraction. A malformed trusted literal can throw. Apply input and exponent limits before accepting untrusted strings.

## Round deliberately

Convert to the destination unit first. Rounding 1.49 kg to whole kilograms before converting gives 1000 g. Converting first gives 1490 g. Round only at the precision required by the destination.

| `Rounding` | 2.5 | −2.5 | 3.5 | −2.1 |
| --- | ---: | ---: | ---: | ---: |
| `halfAwayFromZero` (default) | 3 | −3 | 4 | −2 |
| `halfEven` | 2 | −2 | 4 | −2 |
| `floor` | 2 | −3 | 3 | −3 |
| `ceiling` | 3 | −2 | 4 | −2 |
| `truncate` | 2 | −2 | 3 | −2 |

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final mass = Units.gram.exact(Rational.parse('1.005'));
  final fixedDigits = MeasurementFormatter(
    fractionDigits: 2,
    trimZeros: false,
    rounding: Rounding.halfEven,
  );
  assert(fixedDigits.format(mass) == '1.00 g');
  assert(MeasurementFormatter().format(mass) == '1.01 g');
  final integer = mass.toUnit(Units.milligram).roundedInRange(
    minimum: 0,
    maximum: 2147483647,
  );
  assert(switch (integer) { Success(value: 1005) => true, _ => false });
}
```

- `rounded()` returns a `BigInt`. Keep it for arbitrary-size whole numbers.
- `roundedInt()` checks `BigInt.isValidInt` after rounding and throws `RangeError` if the integer cannot be represented. Platform integer ranges can differ.
- `roundedInRange` checks the **rounded** result against inclusive bounds and returns `outOfRange` on failure. A negative input just above −0.5 can round to zero. Validate the original sign before rounding when the product forbids negatives.
- `value` converts to a double. It throws `RangeError` for a nonfinite result or a nonzero magnitude that underflows to zero. A finite value can still lose significant digits. Use it for approximate consumers such as a chart coordinate.

## Preserve the selected unit in JSON

`toJson()` creates a `Map<String, String>` with `value` and `unit`. The unit is the catalog ID. The number uses ASCII digits and a period where needed. This is a representation of the original quantity in its chosen unit.

| Exact magnitude | Encoded `value` |
| --- | --- |
| 12.000 | `"12"` |
| 1.2500 | `"1.25"` |
| 2/6 | `"1/3"` |
| 10⁻¹²⁸ | A decimal point followed by 127 zeros and a 1, with a leading zero |
| 10⁻¹²⁹ | A reduced fraction with numerator 1 and denominator 10¹²⁹ |

A terminating decimal needing up to 128 fractional digits is written as a decimal. Longer expansions and repeating fractions use the reduced numerator and denominator. The threshold applies after reduction. This boundary introduces no rounding.

```dart
import 'dart:convert';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final parser = MeasurementParser(locale: 'pt_BR');
  final edge = Units.gram.exact(Rational.parse('1e-128'));
  final tiny = Units.gram.exact(Rational.parse('1e-129'));
  assert(edge.toJson()['value'] == '0.${'0' * 127}1');
  assert(tiny.toJson()['value'] == '1/1${'0' * 129}');

  for (final quantity in [Units.gram(1) / 3, edge, tiny]) {
    final json = jsonEncode(quantity);
    final Object? decoded = jsonDecode(json);
    final restored = parser.readWire(decoded).andThen(
      (value) => parser.readAs<Mass>(value),
    );
    switch (restored) {
      case Success(:final value):
        assert(value == quantity);
        assert(value.unit.id == quantity.unit.id);
        assert(value.magnitude == quantity.magnitude);
      case Failure(:final error):
        throw StateError(error.toString());
    }
  }
}
```

Use `readWire` on a decoded object when exact IDs and string values are required. It accepts additional fields and the parser's numeric grammar, including fractions and exponents. Validate a stricter schema separately. `readJsonAs<Mass>` is a convenient, more permissive decoder for external data. It accepts aliases and native JSON numbers, which may already have lost precision. Handle malformed JSON before calling `readWire` when using `jsonDecode` yourself.

Both ends must share the same definitions. Version the catalog separately for custom units or changing rates. A server consuming this envelope should preserve strings and understand reduced fractions. A decimal-only database column requires an explicit scale and rounding policy.

## Limits and approximations

| Boundary | Behavior |
| --- | --- |
| Arithmetic on rationals | Integer size grows with the calculation. Memory and time remain finite. |
| `MeasurementFormatter.fractionDigits` | 0 through 128 inclusive. An invalid constructor argument throws `RangeError`. Formatting a tiny value can display zero while the underlying rational remains nonzero. |
| `read` free text, `readMagnitude`, structured numeric strings | Up to 4096 UTF-16 code units. Structured unit strings and wire IDs allow up to 128. |
| `readJson` and `readJsonAs` | Up to 8192 UTF-16 code units for the document, plus the decoded field limits. |
| Decimal exponents in measurement input | −1024 through +1024 inclusive. Outside that range the numeric parse fails with `invalidNumber`. |
| `DimensionalValue.power` | −1024 through +1024. Vector terms are bounded to ±1,000,000. |
| Angular degrees and radians | The factor uses a decimal representation of Dart's finite π approximation. Degree-to-radian results inherit that approximation. |
| `LogarithmicScale` | Logarithms and exponentiation use floating point. Apply an appropriate tolerance to results. |

A computed rational can be larger than the parser's transport limits. For example, 10⁴⁰⁹⁶ has 4097 integer digits. A serializer can produce such a value even when the reader will reject it. Check message size before storage or choose a separate, explicitly bounded large-number protocol. Never silently truncate to fit.
