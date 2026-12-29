import 'dart:io';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

import 'support.dart';

void main() {
  final construction = Stopwatch()..start();
  final catalog = UnitCatalog.standard;
  construction.stop();
  final parser = MeasurementParser(catalog: catalog);
  final ids = catalog.units.map((unit) => unit.id).toList(growable: false);
  print(
    'Dart ${Platform.version.split(' ').first} ${Platform.operatingSystem} | ${ids.length} units | cold catalog ${construction.elapsedMicroseconds} µs',
  );
  measure(
    'byId (all IDs)',
    200000,
    (index) => catalog.byId(ids[index % ids.length])!.id.length,
  );
  const tokens = [
    'kg',
    'lb',
    'mL',
    'µg',
    'mg',
    'cups',
    'kilograms',
    'unlisted',
  ];
  measure(
    'resolve (symbols, names, ambiguous, miss)',
    100000,
    (index) => switch (catalog.resolve(tokens[index % tokens.length])) {
      Success(:final value) => value.id.length,
      Failure(:final error) => error.code.index,
    },
  );
  measure(
    'text to typed mass',
    10000,
    (index) =>
        switch (parser.readAs<Mass>(index.isEven ? '1.25 kg' : '1750mg')) {
          Success(:final value) => value.magnitude.numerator.bitLength,
          Failure(:final error) => throw StateError(error.toString()),
        },
  );
}
