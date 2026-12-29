part of '../typed_units_of_measurement.dart';

typedef MeasurementInput = ({Object? value, Object? unit});

final class MeasurementParser {
  MeasurementParser({
    UnitCatalog? catalog,
    String locale = 'en_US',
    this.kitchen,
    this.grouping = false,
  }) : _catalog = catalog,
       _numbers = _LocaleNumbers(locale);

  final UnitCatalog? _catalog;
  UnitCatalog get catalog => _catalog ?? UnitCatalog.standard;
  final KitchenSystem? kitchen;
  final bool grouping;
  final _LocaleNumbers _numbers;

  static const _maximumLength = 4096;
  static final _invalidSuffix = RegExp(r'[0-9.,+\-/٫٬]');

  MeasurementResult<Quantity<Dimension>> read(Object? input) => switch (input) {
    String text => _text(text),
    {'value': final Object? value, 'unit': final Object? unit} => _fields(
      value,
      unit,
    ),
    (value: final Object? value, unit: final Object? unit) => _fields(
      value,
      unit,
    ),
    [final Object? value, final Object? unit] => _fields(value, unit),
    Quantity<Dimension> quantity => Success(quantity),
    _ => _failure(MeasurementErrorCode.invalidStructure),
  };

  MeasurementResult<Measurement<Kind>> readMagnitude<Kind extends Dimension>(
    String input,
    LinearUnit<Kind> unit,
  ) {
    if (input.length > _maximumLength) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    final text = _numbers.asciiDigits(input.trim());
    final prefix = _prefix.firstMatch(text);
    if (prefix == null || prefix.end != text.length) {
      return _failure(MeasurementErrorCode.invalidNumber);
    }
    final magnitude = _localizedNumber(text);
    return magnitude == null
        ? _failure(MeasurementErrorCode.invalidNumber)
        : Success(unit.exact(magnitude));
  }

  MeasurementResult<Quantity<Dimension>> readWith<Input>(
    Input source,
    MeasurementInput Function(Input) extract,
  ) => read(extract(source));

  MeasurementResult<Quantity<Dimension>> readJson(String json) {
    if (json.length > _maximumLength * 2) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    try {
      return read(jsonDecode(json) as Object?);
    } on FormatException {
      return _failure(MeasurementErrorCode.invalidJson);
    }
  }

  MeasurementResult<Measurement<Kind>> readJsonAs<Kind extends Dimension>(
    String json, {
    Kind? dimension,
  }) => readJson(
    json,
  ).andThen((quantity) => readAs<Kind>(quantity, dimension: dimension));

  MeasurementResult<Quantity<Dimension>> readWire(Object? input) {
    if (input case {'value': String raw, 'unit': String id}) {
      if (id.length > 128 || raw.length > _maximumLength) {
        return _failure(MeasurementErrorCode.outOfRange);
      }
      final unit = catalog.byId(id);
      if (unit == null) return _failure(MeasurementErrorCode.unknownUnit, id);
      final number = _parse(raw);
      if (number == null) return _failure(MeasurementErrorCode.invalidNumber);
      return Success(unit.exact(number));
    }
    return _failure(MeasurementErrorCode.invalidStructure);
  }

  MeasurementResult<Measurement<Kind>> readAs<Kind extends Dimension>(
    Object? input, {
    Kind? dimension,
  }) => read(input).andThen(
    (quantity) => switch (quantity) {
      Measurement<Kind>()
          when dimension == null || quantity.unit.dimension == dimension =>
        Success(quantity),
      ScaleReading<Kind>() => _failure(
        MeasurementErrorCode.incompatibleScale,
        quantity.unit.id,
      ),
      _ => _failure(
        MeasurementErrorCode.incompatibleDimension,
        quantity.unit.id,
      ),
    },
  );

  MeasurementResult<ScaleReading<Kind>> readScale<Kind extends Dimension>(
    Object? input, {
    Kind? dimension,
  }) => read(input).andThen(
    (quantity) => switch (quantity) {
      ScaleReading<Kind>()
          when dimension == null || quantity.unit.dimension == dimension =>
        Success(quantity),
      Measurement<Kind>() => _failure(
        MeasurementErrorCode.incompatibleScale,
        quantity.unit.id,
      ),
      _ => _failure(
        MeasurementErrorCode.incompatibleDimension,
        quantity.unit.id,
      ),
    },
  );

  MeasurementResult<Quantity<Dimension>> _fields(Object? raw, Object? token) {
    if (token is! String) {
      return _failure(MeasurementErrorCode.invalidStructure);
    }
    if (token.length > 128 || (raw is String && raw.length > _maximumLength)) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    final magnitude = switch (raw) {
      num value when value.isFinite => _number(value),
      String value => _parse(value),
      Rational value => value,
      _ => null,
    };
    return _resolve(magnitude, token);
  }

  MeasurementResult<Quantity<Dimension>> _resolve(
    Rational? number,
    String token,
  ) {
    if (number == null) return _failure(MeasurementErrorCode.invalidNumber);
    if (token.trim().isEmpty) return _failure(MeasurementErrorCode.missingUnit);
    return catalog
        .resolve(token, kitchen: kitchen)
        .map((unit) => unit.exact(number));
  }

  static final _decimal = RegExp(
    r'^[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:[eE]([+-]?\d+))?$',
  );
  static final _fraction = RegExp(r'^([+-]?)(?:(\d+) )?(\d+)/(\d+)$');

  static Rational? _parse(String value) {
    final fraction = _fraction.firstMatch(value);
    if (fraction != null) {
      final denominator = BigInt.parse(fraction[4]!);
      if (denominator == BigInt.zero) return null;
      final whole = BigInt.parse(fraction[2] ?? '0');
      final numerator = BigInt.parse(fraction[3]!);
      final result = Rational(whole * denominator + numerator, denominator);
      return fraction[1] == '-' ? -result : result;
    }
    final decimal = _decimal.firstMatch(value);
    if (decimal == null) return null;
    final exponent = int.tryParse(decimal[1] ?? '0');
    if (exponent == null || exponent < -1024 || exponent > 1024) return null;
    return Rational.tryParse(value);
  }

  late final _prefix = _numberPattern();

  RegExp _numberPattern() {
    final decimal = RegExp.escape(_numbers.decimal);
    final group = RegExp.escape(_numbers.group);
    final primary = _numbers.primary;
    final secondary = _numbers.secondary;
    final integer = grouping
        ? '(?:[0-9]{1,$secondary}(?:$group[0-9]{$secondary})*$group[0-9]{$primary}|[0-9]+)'
        : '[0-9]+';
    return RegExp(
      '^[+-]?(?:(?:[0-9]+ )?[0-9]+/[0-9]+|(?:$integer(?:$decimal[0-9]+)?|$decimal[0-9]+)(?:[eE][+-]?[0-9]+)?)',
    );
  }

  MeasurementResult<Quantity<Dimension>> _text(String input) {
    if (input.length > _maximumLength) {
      return _failure(MeasurementErrorCode.outOfRange);
    }
    final text = _numbers.asciiDigits(input.trim());
    final prefix = _prefix.firstMatch(text);
    if (prefix == null) return _failure(MeasurementErrorCode.invalidNumber);
    final token = text.substring(prefix.end).trim();
    if (token.startsWith(_invalidSuffix)) {
      return _failure(MeasurementErrorCode.invalidNumber);
    }
    return _resolve(_localizedNumber(prefix[0]!), token);
  }

  Rational? _localizedNumber(String text) => _parse(
    text.replaceAll(_numbers.group, '').replaceAll(_numbers.decimal, '.'),
  );
}
