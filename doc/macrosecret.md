# MacroSecret integration

[README](../README.md) · [Precision](precision.md) · [Food and labels](food.md)

The package is pure Dart. In Flutter, keep the selected unit and exact quantity in an immutable draft. In the repository adapter, convert to the units required by the Rust endpoint. The package has no dependency on widgets, localization resources, state management or networking.

## Persist the selected value once

| HTTP field | Rust field | Domain representation | Display preference |
| --- | --- | --- | --- |
| `weightInGrams` | `weight_in_grams` | `Units.gram(weightInGrams)` | `weightUnit` selects `kg`, `lb` or `st` |
| `weightGoalInGrams` | `weight_goal_in_grams` | `Units.gram(weightGoalInGrams)` | The same weight preference |
| `heightInCentimeters` | `height_in_centimeters` | `Units.centimeter(heightInCentimeters)` | `heightUnit` selects `cm` or `ftIn` |

The Rust model in this example uses Serde camel-case JSON names and signed 32-bit integers with nonnegative request validation. The create request requires all five fields. The update request allows individual fields to be omitted. Treat nullable response values as absent until the user supplies a measurement. Product-level constraints can be stricter than the transport range.

### Flutter field to Rust update

Pass the locale from the UI, for example `Localizations.localeOf(context).toLanguageTag()`. The example uses plain Dart so it can run without a widget tree. The selector supplies the unit. A change to the selector alone must not reinterpret the old numeric text.

```dart
import 'dart:convert';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<int> weightInGrams(Measurement<Mass> weight) {
  if (weight.magnitude < Rational.zero) {
    return Failure(MeasurementError(MeasurementErrorCode.outOfRange));
  }
  return weight.toUnit(Units.gram).roundedInRange(
    minimum: 0,
    maximum: 2147483647,
  );
}

void main() {
  const locale = 'pt_BR';
  final reader = MeasurementParser(locale: locale);
  final draft = reader.readMagnitude('72,5', Units.kilogram);
  final updated = draft.andThen(weightInGrams);
  switch (updated) {
    case Success(:final value):
      final body = jsonEncode({'weightInGrams': value, 'weightUnit': 'lb'});
      print(body);
    case Failure(:final error):
      print(error.code.name);
  }

  final stored = Units.gram(72500);
  final display = MeasurementFormatter(locale: locale, fractionDigits: 2);
  assert(display.format(stored.toUnit(Units.pound)) == '159,84 lb');
}
```

The user entered kilograms, then selected pounds for display. The example prints the following partial update request.

```json
{"weightInGrams":72500,"weightUnit":"lb"}
```

On the Rust side, this corresponds to `weight_in_grams = Some(72500)` and `weight_unit = Some("lb")` in the update request. The value remains in grams. Round only when crossing into the integer field. The [generic quantity envelope](precision.md#preserve-the-selected-unit-in-json) belongs on an endpoint that explicitly accepts it.

## Reuse the existing preferences

An application adapter can map `WeightUnit.kg`, `WeightUnit.lb` and `WeightUnit.st` to `Units.kilogram`, `Units.pound` and `Units.stone`. Use `MixedUnits.stonesAndPounds` for two columns. `ftIn` is a compound presentation preference. A single `toUnit` call cannot produce both columns.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final picker = MixedUnits.feetAndInches;
  final rows = picker.split(Units.centimeter(178), fractionDigits: 0);
  switch (rows) {
    case Success(:final value):
      assert(value.whole == Units.foot(5));
      assert(value.remainder == Units.inch(10));
    case Failure(:final error):
      throw StateError(error.toString());
  }

  final edited = picker.combine(5, 10).andThen(
    (height) => height.toUnit(Units.centimeter).roundedInRange(
      minimum: 0,
      maximum: 2147483647,
    ),
  );
  switch (edited) {
    case Success(:final value):
      assert(value == 178);
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

`split` rounds the total in minor units before splitting. A result of twelve inches carries into the next foot. Omit `fractionDigits` to retain the exact remainder. `combine` requires a nonnegative whole count and a finite remainder from zero up to, but excluding, the radix. Other predefined pairs cover stones and pounds, pounds and ounces, and hours and minutes.

When restoring a screen, build the draft from the canonical value and derive wheel rows from it. Write a new quantity only on a real edit. Repeatedly saving rounded wheel positions can change a stored value even if the user only changed units.

## Food and recipe input

For fields with known units, `readMagnitude` handles localized decimal input without needing the full catalog. The application owns maximum digits, accepted signs and other product-specific validation. This example uses a storage convention of milligrams and thermochemical calories.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final reader = MeasurementParser(locale: 'pt_BR');
  final milligrams = reader.readMagnitude('125,375', Units.gram).map(
    (portion) => portion.toUnit(Units.milligram).roundedInt(),
  );
  final calories = reader.readMagnitude('15,005', Units.kilocalorie).map(
    (energy) => energy.toUnit(Units.calorie).roundedInt(),
  );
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

The results are 125375 mg and 15005 thermochemical calories. Use `roundedInRange` for externally bounded integer columns. See [the food guide](food.md) for cup context, density and per-serving calculations.

## Migration checks

1. Inventory existing field names, units and rounding rules. Test stored records before changing the adapter.
2. Replace raw domain magnitudes with `Measurement<Mass>`, `Measurement<Length>` or `Measurement<Energy>` at the point where the unit becomes known. Preserve existing preference enums.
3. Keep unit conversion in the adapter or typed domain calculation. Render localized text from the current quantity. Use `UnitDisplay.numberOnly` when the widget renders a separate unit label.
4. Test restoring the draft, switching units twice, a real edit, an omitted goal, an invalid negative input, an integer overflow and a locale change. Check the actual field names and integer values sent through the client's normal request serializer.
5. Resolve the path dependency from a sibling checkout. For portable CI, pin a reviewed package revision alongside the app. The package's Dart checks do not validate the app's routing, HTTP client or Rust service.
