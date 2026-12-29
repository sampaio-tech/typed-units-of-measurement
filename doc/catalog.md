# Catalog and customization

[README](../README.md) · [Typed API](api.md) · [Recipes and nutrition labels](food.md)

## Find a unit or populate a picker

Use `Units.kilogram` when the target is known. For a dynamic choice, narrow a returned unit with a pattern before converting. The following example also lists all selectable metric mass units.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final catalog = UnitCatalog.standard;
  final mass = Units.gram(1000);
  final target = catalog.byId('lb');
  switch (target) {
    case LinearUnit<Mass>():
      print(mass.toUnit(target));
    case null:
      print('Unknown identifier');
    default:
      print('Choose a mass unit');
  }

  final options = catalog.unitsFor(const Mass(), system: UnitSystem.metric);
  for (final unit in options) {
    print('${unit.id} · ${unit.name}');
  }
  final scales = catalog.units.whereType<AffineScale<Temperature>>();
  assert(scales.length == 4);
}
```

| Lookup | Contract |
| --- | --- |
| `byId('mL')` | Exact, case-sensitive ID or `null`. No trimming or alias lookup. |
| `resolve('ml')` | Trims the token, checks IDs, symbols and aliases, then folded names and plurals, then contextual choices. Returns a result. |
| `primaryFor(const Volume())` | Returns the reference linear unit `m³`. Can fail when a subset omits it. |
| `unitsFor(const Volume())` | Linear units of one dimension, with an optional system filter. Affine scales are excluded. |
| `units` | All registered definitions, including scales. Inspect `id`, `symbol`, `name`, `plural`, `aliases`, `dimension`, `factor` and `system`. |

`UnitSystem` groups definitions for discovery. It does not define a universal best unit for a person or country. Choose the subset and ordering a picker needs. For a temperature selector, list affine readings separately from intervals.

## Standard identifiers

The following index covers 909 entries in 39 dimensions. An entry in **Prefix families** stands for the listed ID plus each of the 24 SI prefixes. The last column lists all remaining IDs. The primary ID may appear in either group. Aliases do not count as separate entries.

| Dimension | Primary ID | Count | Prefix families | Other IDs |
| --- | --- | ---: | --- | --- |
| `Acceleration` | `m/s²` | 2 | — | `m/s²`, `g0` |
| `AmountOfSubstance` | `mol` | 25 | `mol` | — |
| `Angle` | `rad` | 29 | `rad` | `°`, `turn`, `arcmin`, `arcsec` |
| `Area` | `m²` | 31 | `m²` | `ha`, `acre`, `in²`, `ft²`, `yd²`, `mi²` |
| `Capacitance` | `F` | 25 | `F` | — |
| `CatalyticActivity` | `kat` | 25 | `kat` | — |
| `Charge` | `C` | 25 | `C` | — |
| `Conductance` | `S` | 25 | `S` | — |
| `Count` | `item` | 2 | — | `item`, `doz` |
| `DataRate` | `bit/s` | 25 | `bit/s` | — |
| `Density` | `kg/m³` | 4 | — | `kg/m³`, `g/mL`, `g/L`, `mg/L` |
| `DynamicViscosity` | `Pa·s` | 2 | — | `Pa·s`, `P` |
| `ElectricCurrent` | `A` | 25 | `A` | — |
| `Energy` | `J` | 77 | `J`, `eV`, `Wh` | `cal`, `kcal` |
| `EnergyPerMass` | `J/kg` | 3 | — | `J/kg`, `kcal/g`, `kJ/g` |
| `FlowRate` | `m³/s` | 4 | — | `m³/s`, `L/s`, `L/min`, `L/h` |
| `Force` | `N` | 25 | `N` | — |
| `Frequency` | `Hz` | 25 | `Hz` | — |
| `Illuminance` | `lx` | 25 | `lx` | — |
| `Inductance` | `H` | 25 | `H` | — |
| `Information` | `bit` | 66 | `bit`, `B` | `Kibit`, `KiB`, `Mibit`, `MiB`, `Gibit`, `GiB`, `Tibit`, `TiB`, `Pibit`, `PiB`, `Eibit`, `EiB`, `Zibit`, `ZiB`, `Yibit`, `YiB` |
| `KinematicViscosity` | `m²/s` | 2 | — | `m²/s`, `St` |
| `Length` | `m` | 32 | `m` | `in`, `ft`, `yd`, `mi`, `nmi`, `Å`, `au` |
| `LuminousFlux` | `lm` | 25 | `lm` | — |
| `LuminousIntensity` | `cd` | 25 | `cd` | — |
| `MagneticFlux` | `Wb` | 25 | `Wb` | — |
| `MagneticFluxDensity` | `T` | 25 | `T` | — |
| `Mass` | `kg` | 34 | `g` | `t`, `ct`, `lb`, `oz`, `st`, `gr`, `oz_t`, `ton_us`, `ton_imp` |
| `MolarConcentration` | `mol/m³` | 3 | — | `mol/m³`, `mol/L`, `mmol/L` |
| `Power` | `W` | 25 | `W` | — |
| `Pressure` | `Pa` | 28 | `Pa` | `bar`, `atm`, `Torr` |
| `Resistance` | `Ω` | 25 | `Ω` | — |
| `SolidAngle` | `sr` | 25 | `sr` | — |
| `Speed` | `m/s` | 4 | — | `m/s`, `km/h`, `mph`, `kn` |
| `Temperature` | `ΔK` | 8 | — | `ΔK`, `Δ°C`, `Δ°F`, `Δ°R`, `°C`, `K`, `°F`, `°R` |
| `Time` | `s` | 29 | `s` | `min`, `h`, `d`, `wk` |
| `Unity` | `one` | 4 | — | `one`, `%`, `‰`, `ppm` |
| `Voltage` | `V` | 25 | `V` | — |
| `Volume` | `m³` | 70 | `L`, `m³` | `in³`, `ft³`, `yd³`, `gal_us`, `qt_us`, `pt_us`, `cup_us`, `fl_oz_us`, `tbsp_us`, `tsp_us`, `gal_imp`, `qt_imp`, `pt_imp`, `fl_oz_imp`, `cup_metric`, `tbsp_metric`, `tsp_metric`, `tbsp_au`, `cup_label`, `fl_oz_label` |

Prefix symbols in ascending order are `q`, `r`, `y`, `z`, `a`, `f`, `p`, `n`, `µ`, `m`, `c`, `d`, `da`, `h`, `k`, `M`, `G`, `T`, `P`, `E`, `Z`, `Y`, `R` and `Q`. Inspect `SiPrefix.values` for names, symbols, decimal exponents and rational factors.

- Prefix grams for mass. `mg` and `Mg` mean milligram and megagram. `µg` accepts `ug`, `μg` and `mcg` as aliases.
- Prefix the length before raising it to a power. `cm²` is 10⁻⁴ m² and `cm³` is 10⁻⁶ m³. Use the catalog for these entries. `SiPrefix.apply` scales the supplied linear unit by the prefix factor once. It does not enforce eligibility or prevent double prefixes.
- `MB` is 1,000,000 bytes and `MiB` is 1,048,576 bytes. `B` denotes bytes and `bit` denotes bits.
- `K`, `°C`, `°F` and `°R` are scales. The IDs starting with `Δ` denote intervals.
- The table lists catalog IDs. Only a subset has named `Units` fields. Use `byId` or `resolve` to find generated entries. See [the definitions](../lib/src/units.dart) and [the catalog tests](../test/catalog_test.dart).

## Add a unit to an existing dimension

Suppose a particular supplier defines a sample vial as exactly 2.5 mL. This is a supplier contract. It does not establish a universal vial capacity.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final vial = Units.milliliter.scaled(
    id: 'supplier_vial_v1',
    symbol: 'vial',
    name: 'sample vial',
    aliases: const ['vials'],
    multiple: Rational.parse('2.5'),
    system: UnitSystem.other,
  );
  final result = UnitCatalog.standard.adding([vial]).andThen(
    (catalog) => MeasurementParser(catalog: catalog).readAs<Volume>('4 vials'),
  );
  switch (result) {
    case Success(:final value):
      assert(value == Units.milliliter(10));
      assert(value.toJson()['unit'] == 'supplier_vial_v1');
    case Failure(:final error):
      throw StateError(error.toString());
  }
  assert(UnitCatalog.standard.byId(vial.id) == null);
}
```

`scaled` multiplies the parent factor by `multiple`. A direct `LinearUnit` constructor instead takes the factor relative to the dimension's primary unit. For volume that primary unit is a cubic meter. Prefer `scaled` when a definition is stated in a familiar unit.

## Add a dimension with no physical conversion

An import may use `cup` and `cups` as inventory counts and omit capacity. Give that source its own dimension, then define a pack in terms of the new reference unit.

```dart
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

final class Scoop {}

void main() {
  final dimension = CustomDimension<Scoop>('batch_scoop');
  final scoop = LinearUnit(
    dimension: dimension,
    id: 'batch_scoop',
    name: 'scoop',
    factor: Rational.one,
    aliases: const ['cup', 'cups'],
  );
  final pack = scoop.scaled(
    id: 'batch_pack',
    name: 'pack',
    multiple: Rational.fromInt(8),
  );
  final result = UnitCatalog.create([scoop, pack]).andThen(
    (catalog) => MeasurementParser(catalog: catalog)
        .readAs<CustomDimension<Scoop>>('2 cups', dimension: dimension),
  );
  switch (result) {
    case Success(:final value):
      assert(value.toUnit(pack).magnitude == Rational.fromInt(1, 4));
      assert(value.tryToUnit(Units.gram) is Failure);
    case Failure(:final error):
      throw StateError(error.toString());
  }
}
```

Use a different tag for each unrelated concept. A custom identity includes the type argument and primary ID. If the same tag is reused with different IDs, the generic type alone cannot distinguish them. Pass `dimension:` when parsing and use checked operations when the runtime identity is uncertain.

## Maintain a registry safely

1. Choose stable IDs. A primary linear unit has factor one and every linear factor must be positive. Supply a concrete dimension type to `LinearUnit`. Unit identifiers, names, symbols and aliases must be nonempty, trimmed, at most 128 UTF-16 code units, and free of ASCII control characters below U+0020. Invalid constructor arguments can throw `ArgumentError`.
2. Register aliases when building a unit. Adding a second definition with an existing ID is a conflict. To revise aliases for an existing ID, construct a new catalog from the intended definitions. Keep previous snapshots for stored records whose semantics differ.
3. Use `UnitCatalog.create` for a scoped allowlist or `adding` to extend a snapshot. Check for `conflictingDefinition` before making the new catalog available. Exact aliases can override generic kitchen fallback, so isolate source-specific meanings.
4. Include all reference units required by `primaryFor`. A reduced catalog can still convert directly when both factors are known. Kitchen fallback uses the original standard definitions present in the snapshot. Reusing an ID on another object does not enable those fallback rules.
5. Version changing factors and save the version alongside serialized quantities. The two-field wire format carries no catalog revision. Add an independent conversion fixture and round-trip test whenever a definition changes.
