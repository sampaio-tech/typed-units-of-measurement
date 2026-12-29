import 'dart:convert';

import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final parser = MeasurementParser(locale: 'pt_BR');
  final formatter = MeasurementFormatter(locale: 'pt_BR', fractionDigits: 2);
  switch (parser.readAs<Mass>('2,5 kg')) {
    case Success(:final value):
      print(formatter.format(value.toUnit(Units.pound)));
      print(jsonEncode(value));
      final length = Units.foot(3) + Units.inch(4);
      print(
        jsonEncode({
          'massGrams': value.toUnit(Units.gram).roundedInt(),
          'lengthMillimeters': length.toUnit(Units.millimeter).roundedInt(),
        }),
      );
    case Failure(:final error):
      print(error);
  }

  print('${parser.catalog.units.length} units available');
  print(Units.fahrenheit(32).inScale(Units.celsius));
  print(Dimensions.area(Units.meter(2), Units.centimeter(75)));
  final speed = Units.kilometer(5)
      .divide(Units.minute(20))
      .andThen((result) => result.inUnit(Units.kilometerPerHour));
  print(switch (speed) {
    Success(:final value) => formatter.format(value),
    Failure(:final error) => error.code.name,
  });
}
