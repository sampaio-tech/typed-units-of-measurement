import 'dart:io';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final construction = Stopwatch()..start();
  final catalog = UnitCatalog.standard;
  construction.stop();
  final parser = MeasurementParser(catalog: catalog);
  final ids = catalog.units.map((unit) => unit.id).toList(growable: false);
  print(
    'Dart ${Platform.version.split(' ').first} ${Platform.operatingSystem} | ${ids.length} units | cold catalog ${construction.elapsedMicroseconds} µs',
  );
  _measure(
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
  _measure(
    'resolve (symbols, names, ambiguous, miss)',
    100000,
    (index) => switch (catalog.resolve(tokens[index % tokens.length])) {
      Success(:final value) => value.id.length,
      Failure(:final error) => error.code.index,
    },
  );
  _measure(
    'text to typed mass',
    10000,
    (index) =>
        switch (parser.readAs<Mass>(index.isEven ? '1.25 kg' : '1750mg')) {
          Success(:final value) => value.magnitude.numerator.bitLength,
          Failure(:final error) => throw StateError(error.toString()),
        },
  );
}

void _measure(String label, int count, int Function(int) action) {
  int sample(int runs) {
    var checksum = 0;
    for (var index = 0; index < runs; index++) {
      checksum += action(index);
    }
    return checksum;
  }

  var checksum = sample(count ~/ 2);
  final samples = <double>[];
  for (var repetition = 0; repetition < 5; repetition++) {
    final watch = Stopwatch()..start();
    checksum += sample(count);
    watch.stop();
    samples.add(watch.elapsedTicks * 1e9 / watch.frequency / count);
  }
  samples.sort();
  print(
    '$label: ${samples[2].toStringAsFixed(1)} ns/op median of 5 × $count, checksum $checksum',
  );
}
