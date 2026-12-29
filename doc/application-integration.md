# Application integration

[README](../README.md) · [Input and errors](input.md) · [Precision](precision.md) · [Food and labels](food.md)

Keep the exact quantity, display preference and storage contract separate. A change of display unit should leave the underlying measurement intact. This guide uses a parcel as an example. The same approach works for a command-line importer, a form or a service.

## Choose a storage contract

| Requirement | Representation | Example |
| --- | --- | --- |
| Retain the original unit and exact magnitude | The package's two-string [wire format](precision.md#preserve-the-selected-unit-in-json) | `{"value":"1/3","unit":"kg"}` |
| Fit an existing integer column | One agreed unit, range and rounding mode | `{"massGrams":2500}` |
| Remember a display choice | A separate catalog ID validated against the dimension | `{"displayUnit":"lb"}` |

The field names in this guide are illustrative. Choose stable names at the transport boundary. For optional fields, distinguish a missing measurement from zero. When an update omits a field, follow the receiving system's rules for retaining or clearing its value.

## Convert a localized field into an integer

Suppose a form accepts kilograms and a service stores nonnegative grams in a signed 32-bit integer. The unit selector supplies the input unit. Validate the original sign, convert to the storage unit and check the rounded result against the receiving range.

```dart
import 'dart:convert';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<int> encodeMass(Measurement<Mass> mass) {
  if (mass.magnitude < Rational.zero) {
    return Failure(MeasurementError(MeasurementErrorCode.outOfRange));
  }
  return mass.toUnit(Units.gram).roundedInRange(
    minimum: 0,
    maximum: 2147483647,
    rounding: Rounding.halfEven,
  );
}

void main() {
  final reader = MeasurementParser(locale: 'pt_BR');
  final input = reader.readMagnitude('2,5', Units.kilogram);
  switch (input.andThen(encodeMass)) {
    case Success(:final value):
      print(jsonEncode({'massGrams': value, 'displayUnit': Units.pound.id}));
    case Failure(:final error):
      print(error.code.name);
  }
}
```

The result is `{"massGrams":2500,"displayUnit":"lb"}`. A consumer reconstructs the measurement with `Units.gram(2500)`. The preference controls how to display it. If a storage field must reject any fractional loss, check `mass.toUnit(Units.gram).magnitude.isInteger` before rounding.

For example, a Flutter client can pass `Localizations.localeOf(context).toLanguageTag()` to the reader. A Rust service using Serde with camel-case JSON keys can map `massGrams` to `mass_grams: i32`. Neither framework is required by the library.

## Restore a display preference

Check an external ID before using it. The following adapter rejects both unknown units and units of an incompatible dimension. The same mass can be rendered repeatedly without parsing a rounded label.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<String> formatMass(Measurement<Mass> mass, String id) {
  final unit = UnitCatalog.standard.byId(id);
  if (unit == null) {
    return Failure(MeasurementError(MeasurementErrorCode.unknownUnit, token: id));
  }
  return mass.tryToUnit(unit).map(
    MeasurementFormatter(locale: 'pt_BR', fractionDigits: 2).format,
  );
}

void main() {
  final mass = Units.gram(2500);
  switch (formatMass(mass, 'lb')) {
    case Success(:final value):
      assert(value == '5,51 lb');
    case Failure(:final error):
      throw StateError(error.toString());
  }
  assert(formatMass(mass, 'm') is Failure<String>);
  assert(mass.magnitude == Rational.fromInt(2500));
}
```

When the choices are fixed, store an enum in the consuming project and use an exhaustive switch to select a `LinearUnit<Mass>`. For a dynamic list, use [the catalog](catalog.md#find-a-unit-or-populate-a-picker). For a separate unit label, select `UnitDisplay.numberOnly`.

## Edit mixed units

A length editor may use two columns for feet and inches. Split the stored length to populate the columns and combine the selected values only when the user makes an edit.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final editor = MixedUnits.feetAndInches;
  final parts = editor.split(Units.millimeter(1016), fractionDigits: 0);
  switch (parts) {
    case Success(:final value):
      assert(value.whole == Units.foot(3));
      assert(value.remainder == Units.inch(4));
    case Failure(:final error):
      throw StateError(error.toString());
  }

  final edited = editor.combine(3, 6).andThen(
    (length) => length.toUnit(Units.millimeter).roundedInRange(
      minimum: 0,
      maximum: 2147483647,
    ),
  );
  switch (edited) {
    case Success(:final value):
      assert(value == 1067);
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

The edited length is exactly 1066.8 mm before integer rounding. `split` rounds the total in minor units before splitting, so twelve inches carry into the next foot. Omit `fractionDigits` for an exact remainder. `combine` requires a nonnegative whole count and a finite remainder from zero up to, but excluding, the radix. Other predefined pairs include pounds and ounces, stones and pounds, and hours and minutes.

## Reuse one adapter for multiple dimensions

A quantity field with a known unit can use `readMagnitude` without initializing the full catalog. Pin the dimension when both input and storage units are provided by the caller. Each field can have its own storage limits.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<int> readField<Kind extends Dimension>(
  MeasurementParser reader,
  String text,
  LinearUnit<Kind> input,
  LinearUnit<Kind> storage,
) {
  return reader.readMagnitude(text, input)
      .andThen((quantity) => quantity.tryToUnit(storage))
      .andThen((quantity) => quantity.roundedInRange(
            minimum: 0,
            maximum: 2147483647,
          ));
}

void main() {
  final reader = MeasurementParser(locale: 'pt_BR');
  final milligrams = readField<Mass>(reader, '125,375', Units.gram, Units.milligram);
  final calories = readField<Energy>(reader, '15,005', Units.kilocalorie, Units.calorie);
  for (final result in [milligrams, calories]) {
    switch (result) {
      case Success(:final value):
        print(value);
      case Failure(:final error):
        print(error.code.name);
    }
  }
}
```

The results are 125375 mg and 15005 thermochemical calories. This adapter bounds the rounded integer. Add any product-specific constraints on raw values before conversion. See [recipes and nutrition labels](food.md) for kitchen conventions, density and per-serving calculations.

## Migration checks

1. Identify existing field names, source units, ranges and rounding rules. Test representative records before changing an adapter.
2. Construct a typed measurement where the unit first becomes known. Preserve the original display preference separately.
3. Restore an existing record and switch display units twice. Verify that the quantity and its stored representation remain unchanged until an actual edit.
4. Test fractional input, locale changes, an omitted value, an invalid sign, an incompatible display unit and an integer overflow.
5. Verify the serialized keys and values using the consuming project's serializer. Check that the receiving system interprets the units and bounds the same way.
