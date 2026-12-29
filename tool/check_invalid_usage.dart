import 'dart:io';

Future<void> main() async {
  const invalid = <String, String>{
    'Units.gram(1) + Units.meter(2);': 'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Units.gram(1).toUnit(Units.second);': 'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Units.celsius(5) + Units.celsius(10);': 'UNDEFINED_OPERATOR',
    'Units.celsius(5).shift(Units.meter(1));': 'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Dimensions.area(Units.meter(1), Units.gram(2));':
        'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Units.kelvin(5).inScale(Units.kelvinInterval);':
        'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Units.meter(3).compareTo(Units.second(2));':
        'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'acceptGrams(UnitContract<Mass,Pounds>(Units.pound).bind(Units.gram(1)));':
        'ARGUMENT_TYPE_NOT_ASSIGNABLE',
    'Units.kilogram(1).toUnit(Units.milliliter);':
        'ARGUMENT_TYPE_NOT_ASSIGNABLE',
  };
  const header = [
    "import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';",
    'final class Grams {}',
    'final class Pounds {}',
    'void acceptGrams(InUnit<Mass,Grams> value) {}',
    'void main() {',
  ];
  final directory = await Directory('.dart_tool').createTemp('type_check_');
  try {
    final source = File('${directory.path}/invalid.dart');
    await source.writeAsString([...header, ...invalid.keys, '}'].join('\n'));
    final result = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--format=machine',
      source.path,
    ]);
    final diagnostics = result.stdout
        .toString()
        .split('\n')
        .where((line) => line.startsWith('ERROR|'))
        .map((line) => line.split('|'))
        .toList();
    final expected = invalid.values.toList();
    final valid =
        result.exitCode != 0 &&
        diagnostics.length == expected.length &&
        expected.indexed.every(
          (pair) => diagnostics.any(
            (diagnostic) =>
                diagnostic[2] == pair.$2 &&
                int.parse(diagnostic[4]) == header.length + pair.$1 + 1,
          ),
        );
    if (!valid) {
      stderr.write(result.stderr);
      stderr.write(result.stdout);
      throw StateError('Unexpected analyzer diagnostics for invalid usage');
    }
    stdout.writeln(
      'Analyzer rejected all ${expected.length} invalid expressions at the expected lines.',
    );
  } finally {
    await directory.delete(recursive: true);
  }
}
