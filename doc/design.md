# Design and provenance

[README](../README.md) · [API](api.md) · [Catalog](catalog.md) · [Recipe conventions](food.md)

## How a quantity moves through the library

1. [The parser](../lib/src/parser.dart) separates localized text from structured values. [The catalog](../lib/src/catalog.dart) resolves tokens to immutable definitions. [The result type](../lib/src/result.dart) carries expected failures through the boundary.
2. [Linear units and affine scales](../lib/src/quantity.dart) create a measurement or a point with a rational magnitude. Typed operands keep the common dimension. [Dimensions](../lib/src/dimension.dart) define nominal identity and the vector used for general products.
3. [Algebra](../lib/src/algebra.dart) combines primary values and normalized dimensions. A general expression recovers a named type by checking the requested unit's vector. Food-specific conversions require an explicit relationship.
4. [Mixed units](../lib/src/mixed_units.dart) and [formatting](../lib/src/format.dart) project values for display. Serialization operates directly on the unrounded quantity. [The precision guide](precision.md) explains the exact representation and transport limits.

For example, a pound has a factor of 0.45359237 relative to the kilogram. A gram has a factor of 0.001. Converting two pounds to grams computes 2 × 0.45359237 ÷ 0.001 = 907.18474. No direct pound-to-gram table entry is required. For an affine scale, first add the source origin to the scaled magnitude, subtract the target origin and then divide by the target interval factor.

## From the article to Dart

Eric Allen, David Chase, Victor Luchangco, Jan-Willem Maessen and Guy L. Steele Jr., [Object-Oriented Units of Measurement](https://doi.org/10.1145/1035292.1029008), OOPSLA 2004. The table connects the paper’s methods to their Dart implementation.

| Paper section | Application here |
| --- | --- |
| §§2–3.1, quantities, kinds and metaclasses | A dimension is a nominal type and an immutable descriptor. Separate sealed hierarchies represent units and quantities. Concrete dimensions constrain the generic receiver. A private marker with `UnitContract` can constrain a boundary to one unit. |
| §3.2, primary units | Each linear unit has one strictly positive rational factor to its primary unit. Converting from A to B multiplies by the factor of A and divides by the factor of B. The primary identifier has factor one. A catalog rejects conflicting definitions. |
| §§3.3–3.4, abelian products and canonical forms | A dimension vector maps base dimensions to signed integer powers. Composition adds exponents, division subtracts them, and exponentiation scales them. Remove zero powers, sort the remaining bases for display, and use the empty vector for unity. Map equality is independent of input order. |
| §§3.5–3.6 and Figure 1, arithmetic and zero | Typed operators retain the left unit and bypass conversion for identical units. Equivalent quantities within the same dimension and point or interval kind have equal hashes. Explicit typed zero preserves the dimension even when the magnitude is zero. |
| §§4.1–4.3, variable exponents, fields and discovered dimensions | Common formulas have statically typed signatures. General products and integer powers return a value with a checked vector. The exact field is rational. Angle, solid angle, count and information retain separate identities. |
| §§4.4–4.5, point coordinates and nonlinear scales | An affine reading carries an interval unit and an origin. Its primary coordinate is the origin plus the reading times the interval factor. Subtraction of readings yields a distance. The logarithmic adapter exposes the positive domain and an explicit reference. |
| §§5–7, efficiency, related approaches and open work | Immutable catalog snapshots support changing conversion contexts without modifying existing quantities. Indexed symbol resolution and direct factors avoid scans and graph searches. The package retains the original unit for display and persistence. |

Dart has reified generics and sealed types. It has no MetaGen metaclasses, dependent integer types, wildcard zero or compiler normalization of arbitrary dimension expressions. The analyzer checks named relationships. A checked projection handles an arbitrary derived vector. The implementation stores a unit reference and a rational magnitude. It makes no claim of primitive boxing cost. Complex fields, general nonlinear calendars, automatic equation solving and polymorphic numeric literals are outside the implemented model.

## Prototype and dependencies

The earlier Creme grocery measurement prototype informed this design. It established typed dimensions, a kilogram reference, symbol factories and dynamic input. Regression tests cover milligram dispatch, centigrams, true subtraction and heterogeneous lists. An unrecognized unit returns its token in a typed error until an explicit definition is supplied. System selection uses a caller-selected target or kitchen policy.

A pure Dart result type keeps the package independent of Flutter and application services. [Rational](https://pub.dev/packages/rational) provides reduced fractions and [intl](https://pub.dev/packages/intl) supplies locale symbols for parsing and the original formatter. The [opt-in display catalogs](localization.md) use generated Unicode CLDR data. The public library exports only the rational type from the former. The library declares no Dart extensions.

### Third-party notices

Generated data comes from Unicode CLDR 48.0.0, copyright © 2004–2025 Unicode, Inc. Preserve the [Unicode License v3 notice](../LICENSE-UNICODE) when distributing these catalogs.

Dart resolves these dependencies from the package manifest. This repository contains no vendored dependency sources. The versions below identify the releases inspected for these notices.

| Package | Role | Attribution and license |
| --- | --- | --- |
| intl 0.20.3 | Locale symbols | Copyright 2013, the Dart project authors. [BSD 3-Clause](https://pub.dev/packages/intl/versions/0.20.3/license) |
| rational 2.3.0 | Exact arithmetic | Copyright 2013 Alexandre Ardhuin. [Apache License 2.0](https://pub.dev/packages/rational/versions/2.3.0/license) |
| lints 6.1.0 | Development checks | Copyright 2021, the Dart project authors. [BSD 3-Clause](https://pub.dev/packages/lints/versions/6.1.0/license) |
| test 1.34.0 | Development tests | Copyright 2014, the Dart project authors. [BSD 3-Clause](https://pub.dev/packages/test/versions/1.34.0/license) |

These notices describe the third-party packages. Consult the license files of the versions resolved by your application when distributing a build.

## Unit definitions

| Family | Basis |
| --- | --- |
| SI bases, coherent derived units, accepted non-SI units, time, electronvolt and prefixes | [BIPM SI Brochure](https://www.bipm.org/en/publications/si-brochure) and [27th CGPM Resolution 3](https://www.bipm.org/en/-/resolution-cgpm-27-3). Apply prefixes to grams for mass, and raise a length prefix to the second or third power for area or volume. A day is 86,400 seconds. A week is seven such days. |
| Mass, length, area, energy, acceleration, pressure, viscosity and temperature | [NIST SP 811, Appendix B.8](https://www.nist.gov/pml/special-publication-811/nist-guide-si-appendix-b-conversion-factors/nist-guide-si-appendix-b8). The international inch is 0.0254 m. The avoirdupois pound is 0.45359237 kg. Thermochemical calories use 4.184 J. Celsius uses 273.15 K for its origin. A Fahrenheit degree spans 5/9 K. |
| US customary volume and customary ratios | [NIST Handbook 44, Appendix C](https://www.nist.gov/system/files/documents/2025/12/30/appc-26-HB44-20251222.pdf). Derive a US gallon from 231 cubic inches, with 16 cups or 128 fluid ounces per gallon, 16 tablespoons per cup and three teaspoons per tablespoon. The resulting cup is 236.5882365 mL. |
| Imperial volume and stone | [UK Weights and Measures Act 1985, Schedule 1](https://www.legislation.gov.uk/ukpga/1985/72/schedule/1). An imperial gallon is 4.54609 L and contains 160 imperial fluid ounces. One stone is 14 pounds. |
| US nutrition labels | [21 CFR §101.9](https://www.law.cornell.edu/cfr/text/21/101.9) and [21 CFR §101.12](https://www.law.cornell.edu/cfr/text/21/101.12). The kitchen profile uses 240 mL per cup, 30 mL per fluid ounce, 15 mL per tablespoon and 5 mL per teaspoon. These values are specific to the label convention. |
| Brazilian household capacities | [ANVISA IN 75/2020, Annex VII](https://bvsms.saude.gov.br/bvs/saudelegis/anvisa/2020/IN%2075_2020_.pdf#page=19). The [label importer example](food.md#scope-brazilian-household-measures-to-a-label-importer) defines a scoped catalog. These IDs are outside the standard catalog. |
| Metric and Australian kitchen profiles | [NSW Health, Caring for Children](https://www.health.nsw.gov.au/heal/Publications/caring-for-children-manual.pdf#page=120) identifies the 250 mL metric cup and 20 mL Australian tablespoon. The package's metric profile pairs the 250 mL cup with explicit 15 mL and 5 mL spoons. |
| Information and data rate | [NIST binary prefixes](https://pml.nist.gov/cuu/Units/binary.html). A byte contains eight bits. Decimal prefixes scale by powers of ten. Binary multiples use powers of 1024. |

Finite definitions are entered as decimal strings or integer ratios. Unit relationships are computed from those definitions without intermediate display rounding. The degree uses Dart's finite approximation of π divided by 180, so conversion between angular degrees and radians is approximate. Logarithms and powers in `LogarithmicScale` also use floating point. No default density, serving mass, month length or currency exchange rate is assumed.

## Verification and cost

The [fixture file](../test/fixtures/conversions.json) has 56 independent expectations, including one explicitly incompatible pair. It mixes direct reference values with alternate relationships such as acres per square mile and cubic inches per gallon. Separate tests walk every catalog entry, reference unit, name, alias and exact wire round trip. The [analyzer probe](../tool/check_invalid_usage.dart) checks nine incompatible expressions. Round trips alone cannot establish physical correctness. The fixture set samples the reference families and does not constitute independent certification of every entry.

Index construction is linear in the number of definitions and tokens, plus the cost of their strings and numeric factors. Reuse `UnitCatalog.standard` and the parser. Hash lookup is expected O(1) with respect to catalog size for a bounded token. Resolving text also costs time proportional to input length. Filtering a picker visits the selected dimension's units. Conversion takes a fixed number of arithmetic operations, whose cost depends on integer size. A vector with k distinct dimensions takes O(k log k) work to order. Exact arithmetic can grow large.

A local macOS arm64 run with Dart 3.12.2 in JIT mode built the 909-entry catalog in 45.2 ms. The median of five warmed batches was 24.1 ns per identifier lookup (200,000 operations), 84.5 ns per mixed resolution (100,000) and 2.24 µs per typed mass parse (10,000). The [benchmark](../benchmark/lookup.dart) consumes results with checksums and includes misses and ambiguity in its mixed workload. Rerun on the target platform. These observations establish neither a latency guarantee nor a device UI frame budget.

## Maintain definitions and compatibility

| Change | Checks before release |
| --- | --- |
| Add a linear unit | Record a primary source and its convention. Derive an exact positive factor or document the approximation. Check IDs, symbols, plurals, aliases and case-sensitive prefix collisions. Register the definition in the standard sequence if intended for general discovery. |
| Add a dimension | Define its nominal identity, primary linear unit and vector. Test an allowed relationship and an invalid projection. A new sealed subtype can require changes in consumers' exhaustive switches. |
| Add a scale | Specify origin and interval separately. Test a reference point, another point and a difference in both directions. |
| Change parsing or formatting | Verify supported locales, grouping opt-in, malformed values and number-only fields. Include a regression for the former behavior and check the persisted form independently of display. |
| Change stored semantics | Preserve existing IDs and factors for historical records, or provide a versioned migration. An alias change affects imported text even when the canonical ID stays stable. |
| Update documentation | Recount entries from the public catalog, check every ID family, run each Dart block with assertions enabled, verify the examples and negative expressions, and run the [root checks](../README.md#run-the-examples-and-checks). |

Use [catalog fixtures](../test/catalog_test.dart) for independent conversions, [algebra tests](../test/algebra_test.dart) for typed relationships and [parser tests](../test/parser_test.dart) for external input. A useful regression asserts both the magnitude and the selected unit when representation matters. Two values can compare equal even if a serializer dropped the original unit.
