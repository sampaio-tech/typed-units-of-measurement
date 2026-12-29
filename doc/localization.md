# Localized quantities with Unicode CLDR

[README](../README.md) · [Runnable example](../example/localization.dart) · [Language modules](../lib/l10n) · [Unit mapping](../tool/cldr_units.json) · [Input](input.md)

Choose the language of a label separately from the measurement stored in a record. A reader in Cairo and a reader in São Paulo can see the same recipe with different text, digits and spacing. Each quantity keeps its original unit, exact magnitude and conversion policy.

## Choose the modules to ship

Import `localization.dart` for the public API and the [language files](../lib/l10n) you need. Build one immutable selection, look up the user's tag when it changes and reuse a formatter for each display style. No Flutter binding, files, network or generator are required at runtime.

```dart
import 'package:typed_units_of_measurement/l10n/ar.dart' as ar;
import 'package:typed_units_of_measurement/l10n/fr.dart' as fr;
import 'package:typed_units_of_measurement/localization.dart';

void main() {
  final languages = UnitLocalizations([ar.catalog, fr.catalog]);
  final locale = languages.lookup('ar_EG');
  final spoken = MeasurementFormatter.localized(locale, grouping: true);
  final narrow = MeasurementFormatter.localized(locale, width: UnitWidth.narrow);
  final editable = MeasurementFormatter.localized(
    locale,
    display: UnitDisplay.numberOnly,
  );
  final value = Units.meter.exact(Rational.parse('1234.5'));
  assert(spoken.format(value) == '١٬٢٣٤٫٥ متر');
  assert(narrow.format(Units.meter(3)) == '٣ م');
  assert(editable.format(value) == '١٢٣٤٫٥');
  assert(languages.lookup('fr_CA')!.tag == 'fr-CA');
  assert(languages.lookup('ja') == null);
}
```

For a picker, keep the `Unit` as the option value. Render a sample amount in context. Two units can have identical abbreviations. Show the ID or a convention label when a choice could be ambiguous. For a list of available tags in a module, inspect `ar.catalog.locales.map((data) => data.tag)`.

### How tags resolve

- Pass the language, script and region from the UI, for example `sr-Latn-RS`. Both hyphens and underscores work and case is normalized. In Flutter, `Localizations.localeOf(context).toLanguageTag()` keeps the script.
- The resolver uses CLDR language, script and unambiguous territory aliases, explicit locales, likely scripts and parent locales. Examples include `iw_IL` → `he`, `zh_TW` → `zh-Hant`, `sr_ME` → `sr-Latn-ME`, `en_US` → `en` and `pt_BR` → `pt`. An unknown region such as `ar_ZZ` falls back to `ar`. Full CLDR JSON already includes inherited unit data. For plurals, `pt-AO` follows `pt-PT` and differs from `pt` at zero.
- `lookup` returns a `UnitLocale?`. Inspect `tag` for the resolved catalog. If lookup fails, `MeasurementFormatter.localized(null)` uses English names and US numbers. To select a specific fallback, import it and pass `languages.lookup(tag) ?? languages.lookup('fr')`.
- This is a catalog selector for locale identifiers. It does not negotiate an Accept-Language header or validate all BCP 47 syntax. Extensions such as `-u-nu-latn` are ignored. Use the locale's default numbering system. Multi-target territory aliases require caller selection.

## Formatting and precision

`MeasurementFormatter.localized` defaults to `UnitDisplay.name`, long patterns, two fractional places, trimmed zeros, half-away-from-zero rounding and no grouping. Select `UnitWidth.short` or `UnitWidth.narrow` for constrained space. In English the three styles produce `2 meters`, `2 m` and `2m`. A locale may reuse a width. CLDR controls spacing and the position of the number. For example the short Akan item pattern is `adeɛ {0}`.

`UnitDisplay.symbol`, `compact`, `identifier` and `numberOnly` retain the package's [display contracts](input.md#format-a-value-for-a-screen) with localized numbers. `separator` joins separately supplied labels or symbols. It does not override spacing inside patterns. The original `MeasurementFormatter(locale: ...)` keeps its existing defaults and uses `intl`.

```dart
import 'package:typed_units_of_measurement/l10n/en.dart' as en;
import 'package:typed_units_of_measurement/localization.dart';

void main() {
  final locale = UnitLocalizations([en.catalog]).lookup('en_US')!;
  final amount = Units.meter.exact(Rational.parse('1.004'));
  final trimmed = MeasurementFormatter.localized(locale);
  final fixed = MeasurementFormatter.localized(
    locale,
    fractionDigits: 1,
    trimZeros: false,
  );
  assert(trimmed.format(amount) == '1 meter');
  assert(fixed.format(amount) == '1.0 meters');
  assert(amount.magnitude == Rational.parse('1.004'));
  assert(locale.cardinal('1.0') == Cardinal.other);
}
```

Rounding uses rational arithmetic once at the display boundary. The visible fixed decimal supplies the plural operands. English distinguishes `1` and `1.0`. Arabic classifies `9007199254741099` as `many` because the last two digits are 99. Passing that value through a binary double can change its category. Use `Rational.parse` on the original decimal text and preserve the [wire form](precision.md).

The generated cardinal predicates use exact `BigInt` comparisons and remainders. They handle the absolute value, integer part, visible fraction length, fractional digits with and without trailing zeros, and exponent zero for fixed decimals. An integer range test on a non-integral value fails before negation. The formatter supports 0–128 fractional places. It has no compact-exponent, range, ordinal, grammatical case or sentence-agreement engine. `UnitDisplay.compact` only joins the number and symbol.

For lower-level display work, `UnitLocale.cardinal` and `number` take a fixed ASCII decimal, with optional leading minus and a period for fractions. Invalid text throws `FormatException`. Use the [typed parser](input.md) for untrusted input. `pattern(id, width, cardinal)` returns a template, its `other` form when the category is absent, or null for an unmapped ID. Direct pattern lookup assumes the standard ID. The formatter checks unit identity as well.

## Arabic and Hebrew

| Locale | Two meters | Default digits | Example |
| --- | --- | --- | --- |
| `ar` | `2 متر` | Latin | `3 أمتار` |
| `ar_EG` | `٢ متر` | Arabic-Indic | `٣ أمتار` |
| `ar_SA` | `متران` | Arabic-Indic | `١١ مترًا` |
| `he_IL` | `2 מטרים` | Latin | `1 מטר` |

The formatter preserves pattern order, spaces, digit sets, minus signs and marks supplied by CLDR. For negative numbers the CLDR minus includes U+061C in Egyptian and Saudi Arabic and U+200E in generic Arabic and Hebrew. Source literals escape these marks. No extra direction overrides or isolate controls are inserted. Render the label as one text run with the appropriate UI direction. In mixed-direction text, isolate the run in the view layer, for example with HTML `bdi`.

A positive pattern can already express one or two without `{0}`. For a negative amount, dropping the number would lose its sign. The formatter then uses the signed number in the `other` pattern or prefixes it if that too has no placeholder. For an editor, use the numeric value and separate unit ID. A display string may omit the number or include direction marks that an input parser rejects.

## Custom translations and safe fallbacks

Return a full pattern from `pattern`. Return null to use the standard mapping. For a custom definition the fallback is its own name or plural, including when its ID collides with a standard unit. This keeps an unrelated custom `m` from silently receiving a meter translation.

```dart
import 'package:typed_units_of_measurement/l10n/fr.dart' as fr;
import 'package:typed_units_of_measurement/localization.dart';

void main() {
  final bundle = Units.gram.scaled(
    id: 'bundle',
    name: 'bundle',
    multiple: Rational.fromInt(250),
  );
  final languages = UnitLocalizations([fr.catalog]);
  final formatter = MeasurementFormatter.localized(
    languages.lookup('fr'),
    pattern: (unit, plural, width, tag) {
      if (unit != bundle || !tag.startsWith('fr')) return null;
      if (width != UnitWidth.long) return '{0} lot';
      return plural == Cardinal.one ? '{0} lot' : '{0} lots';
    },
  );
  assert(formatter.format(bundle(2)) == '2 lots');
  assert(bundle(2).toUnit(Units.gram).magnitude == Rational.fromInt(500));
}
```

The callback receives `Cardinal.zero`, `one`, `two`, `few`, `many` or `other`, the requested width and the resolved tag. Handle all relevant categories in the callback. It runs only with a selected catalog and name display. The existing `label` callback takes precedence and returns a suffix using the rounded `Rational`. Use patterns when a translation needs visible zeros or a different word order.

### Language and market are independent

| Standard ID | Definition | CLDR key or fallback |
| --- | --- | --- |
| `cup_us` | 236.5882365 mL | `volume-cup` |
| `cup_metric` | 250 mL | `volume-cup-metric` |
| `cup_label` | 240 mL | Explicit English label or custom pattern |
| `°C` | Temperature reading | `temperature-celsius` |
| `Δ°C` | Temperature interval | Explicit English interval or custom pattern |

A language change never selects a cup, density, portion or temperature scale. Use [kitchen policies](food.md) at input. Keep a market-specific serving definition if the source requires one. Labeling conventions, metric spoons, binary byte prefixes and intervals cannot safely borrow a nearby CLDR key. The [mapping](../tool/cldr_units.json) is explicit. CLDR supplies presentation data only. The [conversion sources](design.md#unit-definitions) remain authoritative for package factors.

Parsing continues to use `intl` numeric symbols and registered tokens. Importing a language file does not register translated names or widen input locale support. An alias requires an explicit [catalog decision](catalog.md). Never parse a translated label to recover a quantity. A picker can use `MeasurementParser.readMagnitude` for a supported numeric locale and a known unit. For storage, use the canonical ID and exact magnitude.

## Coverage and cost

Unicode CLDR 48.0.0 provides 766 resolved locale datasets grouped into 323 language modules. The 135 mapped standard IDs yield 103,410 locale–unit pairs and 310,230 width entries. Inheritance and root symbols count as available patterns. These counts do not imply distinct human translations, translation review, or independent certification of every unit. The [complete standard catalog](catalog.md) has 909 entries.

The core import includes no language catalogs. Each selected module supplies metadata and encoded patterns for its variants. Identical pattern tables are shared, leaving 192 distinct tables. First pattern use decodes one table into an immutable index. Subsequent lookups by ID are expected O(1) with normal hashing. The first standard-unit identity check can also initialize `UnitCatalog.standard`. Locale resolution depends on tag length, and rendering and arbitrary-precision arithmetic depend on digit count.

The three compressed inputs total 13,496,494 bytes in the generator cache. Generated Dart files occupy 1,965,000 bytes, plus the 2,033-byte Unicode notice. The source checkout includes every module. Runtime laziness reduces decoding work and allocation. Static imports determine which modules can contribute to a compiled artifact.

Measured using Dart 3.12.2 on macOS with [the size probe](../benchmark/locale_size.py), compiling small CLI entry points to Kernel without platform or embedded sources.

| Imports | Kernel bytes | Increase over core |
| --- | ---: | ---: |
| Core formatter | 454,184 | 0 |
| Portuguese | 545,096 | 90,912 |
| Arabic | 556,440 | 102,256 |
| Portuguese, Arabic, English and Hebrew | 692,920 | 238,736 |
| All languages | 2,497,856 | 2,043,672 |

These are uncompressed intermediate artifacts. Release AOT, JavaScript, Wasm, deferred loading and application packaging can produce different results. Measure your target separately. One local Dart VM run of [the lookup benchmark](../benchmark/localization.dart) took about 5.7 ms for the first Arabic table lookup, 35 ns per warm pattern lookup and 1.4 µs per formatted amount. JIT compilation and hardware affect these timings.

## Reproduce or update the data

The [generator](../tool/generate_cldr.py) pins the official [Unicode CLDR JSON release 48.0.0](https://github.com/unicode-org/cldr-json/tree/48.0.0) packages `cldr-core`, `cldr-units-full` and `cldr-numbers-full` and their SHA-512 digests. It reads the published npm archives directly without executing package scripts. Unicode data is copyright © 2004–2025 Unicode, Inc. Include the [Unicode License v3 notice](../LICENSE-UNICODE) when redistributing the data.

Use Python 3.10+, curl and the Dart SDK on PATH. The checked-in output was formatted with Dart 3.12.2 in language version 3.9. Run `dart pub get` first. Pass `--dart /path/to/dart` to select a specific SDK.

```sh
python3 tool/generate_cldr.py --check
python3 tool/generate_cldr.py --offline --check
dart test -j 1 test/localization_test.dart
dart example/localization.dart
dart benchmark/localization.dart
python3 benchmark/locale_size.py
```

The first check downloads missing archives into `.dart_tool/cldr/48.0.0`. Offline mode requires that cache. Both verify all hashes, compare generated files byte for byte, check matching licenses, import every language, resolve all locales and 355 default-content tags, check every mapped width against the standard catalog and exercise 1,670 non-compact sample endpoints across 40 cardinal rule sets.

For an upgrade, review the release and license, update the version and published integrity values, then review the explicit unit mapping against CLDR supplemental conversion metadata and the package definitions. Run `python3 tool/generate_cldr.py` to regenerate. Review changes to regional outputs, rules, size and counts. Run both checks and the [full package checks](../README.md#run-the-examples-and-checks). Keep the independent [regional tests](../test/localization_test.dart) under review when Unicode changes a pattern.

The data model follows Unicode Technical Standard #35 on [locale identifiers and inheritance](https://unicode.org/reports/tr35/tr35.html), [numbers and plural operands](https://unicode.org/reports/tr35/tr35-numbers.html) and [unit patterns](https://unicode.org/reports/tr35/tr35-general.html).
