# Input, formatting and failures

[README](../README.md) · [Precision and wire format](precision.md) · [Kitchen conventions](food.md) · [Catalog](catalog.md)

## Select a reader

Use the narrowest reader your input permits. Every method below returns a `MeasurementResult`. An unknown dimension stays visible in the result type.

| Method | Accepted input | Success value |
| --- | --- | --- |
| `readMagnitude(text, Units.gram)` | Localized number in a field whose picker supplies the unit | `Measurement<Mass>` |
| `readAs<Mass>(input)` | Any supported input that identifies a linear mass | `Measurement<Mass>` |
| `readScale<Temperature>(input)` | A temperature reading such as `32 °F` | `ScaleReading<Temperature>` |
| `read(input)` | Localized free text, map, named record, two-element list or existing quantity | `Quantity<Dimension>` |
| `readWith(source, extract)` | An application object mapped to a `MeasurementInput` record | `Quantity<Dimension>` |
| `readJson(text)` | JSON whose decoded value is acceptable to `read` | `Quantity<Dimension>` |
| `readJsonAs<Mass>(text)` | JSON checked as a linear mass | `Measurement<Mass>` |
| `readWire(decoded)` | Decoded map with string `value` and exact `unit` ID | `Quantity<Dimension>` |

### Explicit and implicit units

Free text must include a unit. `read('2')` fails with `missingUnit`. The generic argument to `readAs<Mass>` checks the dimension but cannot determine whether `2` means grams or pounds. Use `readMagnitude('2', Units.pound)` for a field where the selected unit is implicit. A suffix such as `2 kg` in that field fails with `invalidNumber`.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final portuguese = MeasurementParser(locale: 'pt_BR', grouping: true);
  final arabic = MeasurementParser(locale: 'ar_EG');
  final portions = [
    portuguese.readAs<Mass>('1.234,5 g'),
    portuguese.readMagnitude('0,125', Units.kilogram),
    arabic.readMagnitude('١٢٫٥', Units.gram),
  ];
  for (final portion in portions) {
    switch (portion) {
      case Success(:final value):
        print(value.toUnit(Units.gram));
      case Failure(:final error):
        print(error.code.name);
    }
  }
}
```

The output is `1234.5 g`, `125 g` and `12.5 g`. For `ar_EG`, the Arabic decimal separator is `٫`. The locale controls numeric digits and separators. It cannot choose a kitchen convention or translate every unit token.

Grouping defaults to off. Opt in only when the input contract permits it. An English comma and a Portuguese period can both be grouping marks. Replacing every comma with a period can change a quantity by three orders of magnitude. The parser validates group sizes, including secondary groups where supported by `intl`.

### Text grammar

- Use signed integers, decimals, leading decimals such as `.5`, or scientific notation such as `1.5e3 mg` with the selected locale's decimal separator. A leading Unicode minus is accepted in localized text.
- `1/3 kg` and `-1 1/2 kg` are valid. Use one ordinary space between whole and fractional parts. The sign covers the entire mixed number. A zero denominator fails.
- A unit can follow directly, as in `1500mg`, or after whitespace. The remaining text is resolved as a single catalog token. The parser does not evaluate expressions or combine `3 ft 4 in`. Use [mixed units](application-integration.md#edit-mixed-units) for separate picker values.
- Symbols distinguish case. `mg` and `Mg` have different factors. English names and plurals are matched without regard to case. Keep the original spelling when forwarding input to the resolver.

## Adapt records, JSON and existing models

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

final class Shipment {
  const Shipment(this.amount, this.symbol);
  final String amount;
  final String symbol;
}

void main() {
  final reader = MeasurementParser(locale: 'pt_BR');
  const shipment = Shipment('3/8', 'kg');
  final adapted = reader.readWith(
    shipment,
    (row) => (value: row.amount, unit: row.symbol),
  ).andThen((quantity) => reader.readAs<Mass>(quantity));

  final samples = [
    adapted,
    reader.readAs<Mass>({'value': '0.375', 'unit': 'kg'}),
    reader.readAs<Mass>((value: '375', unit: 'g')),
    reader.readAs<Mass>(['375000', 'mg']),
    reader.readJsonAs<Mass>('{"value":"375","unit":"grams"}'),
    reader.readJsonAs<Mass>('"0,375 kg"'),
  ];
  for (final sample in samples) {
    switch (sample) {
      case Success(:final value):
        assert(value == Units.gram(375));
      case Failure(:final error):
        throw StateError(error.toString());
    }
  }
}
```

Structured numeric fields accept a finite `num`, a `Rational` or a numeric string using ASCII digits, an optional sign and a period for decimals. Fraction strings are allowed. The unit must be a string. A named record has exactly the fields `value` and `unit`. A positional Dart record is a different shape. A map may contain extra fields. A JSON string containing free text goes through locale parsing after decoding.

`readWith` calls the extractor directly. Handle missing fields in your adapter and avoid throwing casts. Already constructed quantities pass through `read` unchanged, even with a restricted catalog. When enforcing a catalog allowlist, validate the identifier at the transport boundary. Use [`readWire` for durable data](precision.md#preserve-the-selected-unit-in-json).

## Handle expected failures

`map` transforms a success. `andThen` chains an operation that can itself fail. Both propagate a prior failure. Neither catches exceptions thrown by application callbacks. The following adapter validates a sign before rounding, checks a storage range and retains a meaningful error for the caller.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<int> storedGrams(String input) {
  return MeasurementParser().readAs<Mass>(input).andThen((mass) {
    if (mass.magnitude < Rational.zero) {
      return Failure(MeasurementError(MeasurementErrorCode.outOfRange));
    }
    return mass.toUnit(Units.gram).roundedInRange(
      minimum: 0,
      maximum: 2147483647,
    );
  });
}

void main() {
  for (final text in ['1.25 kg', '-0.1 g', '1 cup', '1 L']) {
    final message = switch (storedGrams(text)) {
      Success(:final value) => '$value g',
      Failure(error: MeasurementError(
        code: MeasurementErrorCode.ambiguousUnit,
        :final candidates,
      )) => 'Choose a definition from ${candidates.join(', ')}',
      Failure(:final error) => error.code.name,
    };
    print(message);
  }
}
```

The parser resolves units before checking the requested dimension. An ambiguous cup can therefore surface before an incompatible mass. On a confirmed selection, re-read the original value with the selected definition and the expected dimension. Never choose the first candidate automatically.

| `MeasurementErrorCode` | Typical cause | Recovery |
| --- | --- | --- |
| `invalidStructure` | Wrong object shape, absent field or non-string unit | Fix the adapter or reject the payload. |
| `invalidJson` | Malformed JSON document | Correct the document or report the transport error. |
| `invalidNumber` | Bad decimal, nonfinite number, invalid exponent or zero denominator in text | Ask for a numeric value in the expected locale. |
| `missingUnit` | Free text has a number only, or the unit field is blank | Require a unit or supply the picker selection explicitly. |
| `unknownUnit` | Unregistered token or alias passed to `readWire` | Inspect `token` and register a verified definition if appropriate. |
| `ambiguousUnit` | A recipe convention is missing | Present `candidates` as choices. |
| `incompatibleDimension` | A length was supplied for a mass | Correct the source or apply a separately measured relationship. |
| `incompatibleScale` | A temperature point was supplied for an interval, or vice versa | Choose the correct reader and unit kind. |
| `outOfRange` | Size, bounds, power or logarithmic domain check failed | Check the relevant [limit](precision.md#limits-and-approximations). |
| `divisionByZero` | Zero divisor in a checked operation | Reject the denominator or defer the calculation. |
| `invalidRoot` | Odd dimension power, negative value or irrational square root | Review the formula or choose an explicit approximation outside this exact operation. |
| `conflictingDefinition` | A registry token or primary identity collides | Rename or remove the conflicting definition and rebuild the snapshot. |
| `missingContext` | Food identity differs from the density's scope | Obtain a measurement for the correct food and preparation. |

Use `error.code` for application logic and map it to localized messages. `token` is nullable and may contain untrusted input. `candidates` is an immutable list of IDs. Do not rely on the exact string produced by `error.toString()`.

## Format a value for a screen

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final amount = Units.gram(1234.5);
  for (final display in UnitDisplay.values) {
    final formatter = MeasurementFormatter(
      locale: 'pt_BR',
      fractionDigits: 2,
      trimZeros: false,
      grouping: true,
      display: display,
    );
    print(formatter.format(amount));
  }
}
```

| `UnitDisplay` | Example | Typical use |
| --- | --- | --- |
| `symbol` | `1.234,50 g` | A quantity next to a food name |
| `name` | `1.234,50 gramas` | A spoken description or expanded row |
| `identifier` | `1.234,50 g` | An inspector displaying the catalog ID |
| `compact` | `1.234,50g` | A small label |
| `numberOnly` | `1.234,50` | A picker with the unit in a separate column |

Defaults are `en_US`, two fractional digits, trimmed zeros, no grouping, a space separator and `UnitDisplay.symbol`. Use `separator: '\u00a0'` for a nonbreaking space. Compact and numeric-only output omit the separator.

The original formatter uses English names with a Portuguese subset for `UnitDisplay.name`. For offline plural rules, regional variants, RTL patterns and custom translations, see [Unicode CLDR localization](localization.md). A `label` callback accepts the unit, rounded `Rational` and resolved locale. A translated label is presentation text. Register it as an alias separately if it must be accepted as input. Reuse a formatter for a list of rows and keep the original quantity for calculations.
