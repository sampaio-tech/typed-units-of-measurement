import 'dart:convert';

import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

void main() {
  final parser = MeasurementParser(
    locale: 'pt_BR',
    kitchen: KitchenSystem.metric,
  );
  final formatter = MeasurementFormatter(locale: 'pt_BR', fractionDigits: 2);
  switch (parser.readAs<Mass>('72,5 kg')) {
    case Success(:final value):
      final weightInGrams = value.toUnit(Units.gram).roundedInt();
      final height = Units.foot(5) + Units.inch(10);
      final heightInCentimeters = height.toUnit(Units.centimeter).roundedInt();
      print(
        jsonEncode({
          'weightInGrams': weightInGrams,
          'weightUnit': 'lb',
          'heightInCentimeters': heightInCentimeters,
          'heightUnit': 'ftIn',
        }),
      );
      print(formatter.format(value.toUnit(Units.pound)));
      print(jsonEncode(value));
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
