# Typed units of measurement

Keep the unit attached to a number from the moment you read it until you display or store it. This pure Dart package combines typed arithmetic, exact rational values and localized input. The [standard catalog](doc/catalog.md) contains **909 units and scales across 39 named dimensions**.

## Localization at a glance

[Unicode CLDR 48.0.0](doc/localization.md) provides **long, short and narrow patterns for 135 standard unit IDs** across **766 locales in 323 languages**. Coverage includes inherited patterns and shared symbols. Unmapped units use their own names unless you supply a custom label.

- **Display** — Import only the [language modules](lib/l10n) you need. The formatter decodes the selected locale’s patterns on first use. It selects plurals from the exact displayed decimal, including visible zeros, and preserves right-to-left (RTL) patterns for Arabic and Hebrew.
- **Numbers** — The localized formatter uses CLDR digits and separators. Locales can share a number format. The original formatter and [numeric input](doc/input.md) use the locales supported by `intl`.
- **Input** — The parser recognizes registered IDs, symbols, names and aliases. To accept a translated label, [register an alias](doc/catalog.md) explicitly.

## What goes wrong with a plain number?

| Problem | How the library helps |
| --- | --- |
| A reader sends pounds to a function expecting grams. | Accept `Measurement<Mass>` and convert once with `toUnit(Units.gram)`. Use a [unit contract](doc/api.md#require-a-specific-representation) when the function requires a fixed representation. |
| A calculation adds a length to a mass. | Dart rejects the expression when the types are known. Checked operations return a typed failure for mixed input. |
| A third of a serving drifts after repeated rounding. | Keep a `Rational` through calculation and storage. Choose rounding at the boundary. |
| `1,5` or `١٢٫٥` is misread by an English-only field. | Select the input locale. Supply the unit separately for a numeric picker. |
| A recipe says `cup` without a convention. | Get candidate IDs and select the appropriate recipe or label definition. A food-specific mass needs more information. |
| A supplier uses its own scoop. | Add a scoped unit or dimension with aliases and an explicit conversion policy. |

## Academic inspiration

This library draws on **Object-Oriented Units of Measurement** by Eric Allen, David Chase, Victor Luchangco, Jan-Willem Maessen and Guy L. Steele Jr. The paper appeared at OOPSLA 2004 and in *ACM SIGPLAN Notices*, volume 39, issue 10, October 2004, pages 384–403. [DOI 10.1145/1035292.1029008](https://doi.org/10.1145/1035292.1029008).

The paper inspired the separation of dimensions, units and quantities, conversion through a primary unit, and the distinction between a scale reading and an interval. For example, subtracting two temperatures gives a temperature difference.

This Dart implementation uses sealed classes and generics for known dimensions, rational arithmetic for exact calculations, and explicit results for uncertain input. Dart lacks the paper’s type-level algebra for arbitrary products. The library therefore checks general dimension vectors at runtime when projecting a result into a named unit. See [the design guide](doc/design.md#from-the-article-to-dart) for the correspondence between the paper and the API.

## Install from a local checkout

Use Dart 3.9 or later in the 3.x series. Place this [package checkout](https://github.com/sampaio-tech/typed-units-of-measurement) beside the application under `typed_units_of_measurement`. Add the following dependency to the application's `pubspec.yaml`.

```yaml
dependencies:
  typed_units_of_measurement:
    path: ../typed_units_of_measurement
```

Run `dart pub get` in a Dart application or `flutter pub get` in a Flutter application. Import the public entry point shown below. A path dependency requires the same directory layout in CI.

## Convert, calculate and display

Paste this complete program into the consuming project.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final Measurement<Mass> remaining = Units.kilogram(1) - Units.gram(250);
  final portion = remaining / 3;
  final grams = portion.toUnit(Units.gram);
  final label = MeasurementFormatter(locale: 'pt_BR', display: UnitDisplay.name);

  print(label.format(grams));
  print(Units.fahrenheit(32).inScale(Units.celsius));
  print(Dimensions.area(Units.meter(2), Units.centimeter(75)));
}
```

The output is `250 gramas`, `0 °C` and `1.5 m²`. Subtraction retains the left unit. The explicit conversion selects grams for presentation. Formatting leaves the value unchanged.

## Read once, then work with a typed value

```dart
import 'dart:convert';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final parser = MeasurementParser(locale: 'pt_BR');
  final result = parser.readAs<Mass>('1,5 kg');
  switch (result) {
    case Success(:final value):
      print(value.toUnit(Units.gram).roundedInt());
      print(jsonEncode(value));
    case Failure(:final error):
      print(error.code.name);
  }
}
```

The successful branch prints `1500` and `{"value":"1.5","unit":"kg"}`. Try `1,5 L` to see `incompatibleDimension`. If the field has a separate unit selector, use `parser.readMagnitude('1,5', Units.kilogram)`. A bare number in free text produces `missingUnit`.

## Display a quantity in several languages

Select a locale at runtime from the languages you import. The catalogs work offline, and the original formatter and parser remain available without these imports.

```dart
import 'dart:convert';

import 'package:typed_units_of_measurement/l10n/ar.dart' as ar;
import 'package:typed_units_of_measurement/l10n/en.dart' as en;
import 'package:typed_units_of_measurement/l10n/pt.dart' as pt;
import 'package:typed_units_of_measurement/localization.dart';

void main() {
  final languages = UnitLocalizations([ar.catalog, en.catalog, pt.catalog]);
  final distance = Units.meter(2);
  for (final tag in ['en_US', 'pt_BR', 'ar', 'ar_EG', 'ar_SA']) {
    final formatter = MeasurementFormatter.localized(languages.lookup(tag));
    print('$tag  ${formatter.format(distance)}');
  }
  print(jsonEncode(distance));
}
```

The same two meters appear as `2 meters`, `2 metros`, `2 متر`, `٢ متر` and `متران`. The Saudi Arabic dual already expresses the number. The stored quantity stays `{"value":"2","unit":"m"}` in every language. Use a separate numeric field for editing. See [localization](doc/localization.md) for custom labels, plural rules, RTL text, fallback, data licensing and measured size.

## Pick a guide

| I want to… | Start here |
| --- | --- |
| Write generic functions, compare quantities or work with temperature | [Typed API and arithmetic](doc/api.md) |
| Read strings, JSON, records or application objects and handle errors | [Input and error cookbook](doc/input.md) |
| Translate values, handle RTL text or ship selected languages | [Unicode CLDR localization](doc/localization.md) |
| Preserve a decimal beyond double precision, choose rounding or serialize fractions | [Precision and wire format](doc/precision.md) |
| Find symbols, list a picker, register aliases or add a new dimension | [Catalog and customization](doc/catalog.md) |
| Interpret cups, calories, densities and portion counts | [Recipes and nutrition labels](doc/food.md) |
| Save measurements, restore display units and edit mixed units | [Application integration](doc/application-integration.md) |
| Review conversion sources, performance or maintenance checks | [Design and provenance](doc/design.md) |

## Run the examples and checks

From the package root, run the following commands. The [example](example/typed_units_of_measurement.dart) exercises the exported API. The [negative usage check](tool/check_invalid_usage.dart) verifies nine analyzer diagnostics in a temporary file. The benchmark measures lookup and parsing separately from correctness tests.

```sh
dart pub get
dart example/typed_units_of_measurement.dart
dart example/localization.dart
dart format --output=none --set-exit-if-changed lib test tool benchmark example
dart analyze --fatal-infos
dart test -j 1 -r expanded
dart tool/check_invalid_usage.dart
dart benchmark/lookup.dart
dart benchmark/localization.dart
```
