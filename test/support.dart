import 'package:test/test.dart';
import 'package:typed_units_of_measurement/typed_units_of_measurement.dart';

Value success<Value>(MeasurementResult<Value> result) => switch (result) {
  Success(:final value) => value,
  Failure(:final error) => fail(error.toString()),
};

void failure<Value>(
  MeasurementResult<Value> result,
  MeasurementErrorCode code,
) {
  switch (result) {
    case Success(:final value):
      fail('Unexpected success: $value');
    case Failure(:final error):
      expect(error.code, code);
  }
}
