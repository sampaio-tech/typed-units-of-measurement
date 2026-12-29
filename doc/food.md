# Recipes and nutrition labels

[README](../README.md) · [Input and errors](input.md) · [Custom catalogs](catalog.md) · [Application integration](application-integration.md)

A recipe, a package label and an inventory system can all say “cup” while referring to different quantities. Record the source convention with the data. A Portuguese interface can display a US recipe. A Brazilian label can be read on an English-speaking device.

## Choose the convention from the source

| Source | How to select it | One cup | One tablespoon | One teaspoon |
| --- | --- | ---: | ---: | ---: |
| US customary recipe | `KitchenSystem.usCustomary` | 236.5882365 mL | 14.78676478125 mL | 4.92892159375 mL |
| US nutrition label | `KitchenSystem.nutritionLabel` | 240 mL | 15 mL | 5 mL |
| Package metric recipe profile | `KitchenSystem.metric` | 250 mL | 15 mL | 5 mL |
| Australian recipe profile | `KitchenSystem.australian` | 250 mL | 20 mL | 5 mL |
| Brazilian label following ANVISA IN 75/2020, Annex VII | Scoped custom catalog below | 200 mL | 10 mL | 5 mL |

The US label capacities come from [21 CFR §101.9(b)(5)(viii)](https://www.law.cornell.edu/cfr/text/21/101.9). The Brazilian household measures come from [ANVISA IN 75/2020, Annex VII](https://bvsms.saude.gov.br/bvs/saudelegis/anvisa/2020/IN%2075_2020_.pdf#page=19). See [definition sources](design.md#unit-definitions) for customary and Australian measures. These profiles select capacities. They do not apply jurisdiction-specific label rounding, portion rules or compliance checks.

`KitchenSystem.imperial` resolves imperial fluid ounces, gallons, quarts and pints. A bare `cup` has no imperial default. `fl oz` requires a supported convention. The bare symbol `oz` always selects the standard avoirdupois mass. Even the US nutrition profile does not replace it with the label-specific 28 g reference. When the source explicitly requires that reference, handle it in a dedicated adapter or use a distinct scoped ID.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final reader = MeasurementParser(locale: 'pt_BR');
  switch (reader.readAs<Volume>('1,5 xícaras')) {
    case Failure(:final error):
      assert(error.code == MeasurementErrorCode.ambiguousUnit);
      print(error.candidates);
    case Success(:final value):
      print(value);
  }

  final label = MeasurementParser(
    locale: 'pt_BR',
    kitchen: KitchenSystem.nutritionLabel,
  );
  final amount = label.readAs<Volume>('1,5 xícaras');
  switch (amount) {
    case Success(:final value):
      assert(value == Units.milliliter(360));
      assert(value.unit.id == 'cup_label');
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

Default candidates are limited to the built-in definitions present in the reader's catalog. A consumer supporting additional conventions must offer those choices separately. An explicit ID such as `cup_us`, `cup_label` or `cup_metric` selects that exact unit regardless of the fallback profile.

## Scope Brazilian household measures to a label importer

The current package has no built-in Brazilian label profile. This example creates a separate snapshot for a source known to use the cited definitions. The `br_label_*` identifiers are application-defined. Register them on every reader of records produced by this importer.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

MeasurementResult<UnitCatalog> brazilianLabelCatalog() {
  LinearUnit<Volume> measure(
    String id,
    String name,
    int milliliters,
    List<String> aliases,
  ) => Units.milliliter.scaled(
    id: id,
    name: name,
    multiple: Rational.fromInt(milliliters),
    aliases: aliases,
    system: UnitSystem.other,
  );

  return UnitCatalog.standard.adding([
    measure('br_label_cup', 'Brazilian label cup', 200,
        ['xícara de chá', 'xícaras de chá', 'xícara', 'xícaras', 'cup', 'cups']),
    measure('br_label_tbsp', 'Brazilian label tablespoon', 10,
        ['colher de sopa', 'colheres de sopa', 'tbsp']),
    measure('br_label_tsp', 'Brazilian label teaspoon', 5,
        ['colher de chá', 'colheres de chá', 'tsp']),
  ]);
}

void main() {
  final amount = brazilianLabelCatalog().andThen(
    (catalog) => MeasurementParser(catalog: catalog, locale: 'pt_BR')
        .readAs<Volume>('1,5 xícaras de chá'),
  );
  switch (amount) {
    case Success(:final value):
      assert(value == Units.milliliter(300));
      assert(value.toJson()['unit'] == 'br_label_cup');
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

Exact aliases resolve ahead of kitchen fallback. Keep this reader isolated from unrelated recipes. Use the declared mass or volume directly when the label supplies it. A household measure can also be a rounded description of a product-specific serving.

## Convert volume to mass only with a measured relationship

Use a positive density for the same food and preparation. The numbers below describe a fictional test batch measured at 240 g for 300 mL. They provide no default for actual ingredients.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  const foodId = 'fixture-preparation-a';
  final density = Dimensions.density(Units.gram(240), Units.milliliter(300));
  final mass = density.andThen((measured) {
    if (measured.magnitude <= Rational.zero) {
      return Failure<Measurement<Mass>>(
        MeasurementError(MeasurementErrorCode.outOfRange),
      );
    }
    final context = FoodDensity(foodId: foodId, density: measured);
    return context.massFor(foodId, Units.metricCup(1));
  });
  switch (mass) {
    case Success(:final value):
      assert(value == Units.gram(200));
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

Validate raw mass and volume separately before computing a density from external data. `Dimensions.density` reports division by zero. `FoodDensity` requires a positive density. `massFor` returns kilograms and `volumeFor` returns cubic meters. A mismatched food identifier returns `missingContext`. Include preparation or product version in the identity when it affects the measured relationship.

## Scale a portion by its declared serving size

For a count such as “2 slices”, use the product's measured mass per slice. A count alone carries no universal relationship to grams. For a per-100-gram nutrient table, convert the portion to grams, form a dimensionless ratio, then use the ratio to scale each nutrient. This example uses a fictional table with 8 g of protein per 100 g.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final portion = Units.gram(125);
  final multiplier = portion.toUnit(Units.gram).magnitude / Rational.fromInt(100);
  final protein = Units.gram(8).times(multiplier);
  assert(protein == Units.gram(10));
}
```

Keep the nutrient's unit explicit. `cal` denotes a thermochemical calorie, while `Cal`, `Calorie`, `Calories` and `kcal` select a kilocalorie. Lowercase `calorie` or `calories` is ambiguous in the standard catalog unless the US nutrition-label profile is selected. A kilocalorie is 1000 thermochemical calories or 4.184 kJ. Prefer explicit `kcal` and `kJ` for data exchange.
