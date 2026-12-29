part of '../typed_units_of_measurement.dart';

enum MeasurementErrorCode {
  invalidStructure,
  invalidNumber,
  missingUnit,
  unknownUnit,
  ambiguousUnit,
  incompatibleDimension,
  incompatibleScale,
  invalidJson,
  outOfRange,
  divisionByZero,
  invalidRoot,
  conflictingDefinition,
  missingContext,
}

final class MeasurementError {
  MeasurementError(
    this.code, {
    this.token,
    Iterable<String> candidates = const [],
  }) : candidates = List.unmodifiable(candidates);
  final MeasurementErrorCode code;
  final String? token;
  final List<String> candidates;

  @override
  String toString() => [code.name, ?token, ...candidates].join(' ');
}

sealed class MeasurementResult<Value> {
  const MeasurementResult();

  MeasurementResult<Output> map<Output>(Output Function(Value) transform) =>
      andThen((value) => Success(transform(value)));

  MeasurementResult<Output> andThen<Output>(
    MeasurementResult<Output> Function(Value) transform,
  ) => switch (this) {
    Success(:final value) => transform(value),
    Failure(:final error) => Failure(error),
  };
}

final class Success<Value> extends MeasurementResult<Value> {
  const Success(this.value);
  final Value value;
}

final class Failure<Value> extends MeasurementResult<Value> {
  const Failure(this.error);
  final MeasurementError error;
}

Failure<Value> _failure<Value>(MeasurementErrorCode code, [String? token]) =>
    Failure(MeasurementError(code, token: token));
