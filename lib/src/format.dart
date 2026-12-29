part of '../typed_units_of_measurement.dart';

enum UnitDisplay { symbol, name, identifier, compact, numberOnly }

typedef UnitLabel =
    String Function(Unit<Dimension> unit, Rational displayed, String locale);

final _endingZeros = RegExp(r'0+$');

String _fixed(Rational magnitude, int digits, Rounding mode, bool trim) {
  if (trim && magnitude.isInteger) return magnitude.toString();
  final scaled = digits == 0
      ? _round(magnitude, mode)
      : _round(magnitude * Rational(BigInt.from(10).pow(digits)), mode);
  if (digits == 0) return scaled.toString();
  final absolute = scaled.abs().toString().padLeft(digits + 1, '0');
  final split = absolute.length - digits;
  final fraction = absolute.substring(split);
  final suffix = trim ? fraction.replaceFirst(_endingZeros, '') : fraction;
  return '${scaled.isNegative ? '-' : ''}${absolute.substring(0, split)}${suffix.isEmpty ? '' : '.$suffix'}';
}

final class _LocaleNumbers {
  _LocaleNumbers(String locale) : format = NumberFormat.decimalPattern(locale);
  final NumberFormat format;
  String get decimal => format.symbols.DECIMAL_SEP;
  String get group => format.symbols.GROUP_SEP;
  int get zero => format.symbols.ZERO_DIGIT.codeUnitAt(0);
  late final _groups = format.symbols.DECIMAL_PATTERN
      .split('.')
      .first
      .split(',');
  int get primary => _groups.last.length;
  int get secondary =>
      _groups.length < 3 ? primary : _groups[_groups.length - 2].length;

  String _digits(String text, int from, int to) => from == to
      ? text
      : String.fromCharCodes(
          text.codeUnits.map(
            (code) =>
                code >= from && code < from + 10 ? code - from + to : code,
          ),
        );

  String display(String ascii, bool grouping) {
    final parts = ascii.split('.');
    final sign = ascii.startsWith('-') ? '-' : '';
    final whole = parts.first.substring(sign.length);
    final grouped = StringBuffer(sign);
    for (var index = 0; index < whole.length; index++) {
      final remaining = whole.length - index;
      if (grouping &&
          index > 0 &&
          remaining >= primary &&
          (remaining - primary) % secondary == 0) {
        grouped.write(group);
      }
      grouped.write(whole[index]);
    }
    if (parts.length > 1) grouped.write('$decimal${parts.last}');
    return _digits(grouped.toString(), 48, zero);
  }

  String asciiDigits(String text) =>
      _digits(text, zero, 48).replaceAll('−', '-');
}

final class MeasurementFormatter {
  MeasurementFormatter({
    String locale = 'en_US',
    this.fractionDigits = 2,
    this.trimZeros = true,
    this.grouping = false,
    this.rounding = Rounding.halfAwayFromZero,
    this.display = UnitDisplay.symbol,
    this.label,
    this.separator = ' ',
  }) : _numbers = _LocaleNumbers(locale) {
    RangeError.checkValueInInterval(fractionDigits, 0, 128);
  }

  final _LocaleNumbers _numbers;
  String get locale => _numbers.format.locale;
  final int fractionDigits;
  final bool trimZeros;
  final bool grouping;
  final Rounding rounding;
  final UnitDisplay display;
  final UnitLabel? label;
  final String separator;

  String format(Quantity<Dimension> quantity) {
    final ascii = _fixed(
      quantity.magnitude,
      fractionDigits,
      rounding,
      trimZeros,
    );
    final number = _numbers.display(ascii, grouping);
    final unit = quantity.unit;
    final suffix = switch (display) {
      UnitDisplay.numberOnly => '',
      UnitDisplay.identifier => unit.id,
      UnitDisplay.symbol || UnitDisplay.compact => unit.symbol,
      UnitDisplay.name => _name(unit, Rational.parse(ascii)),
    };
    if (suffix.isEmpty) return number;
    return display == UnitDisplay.compact
        ? '$number$suffix'
        : '$number$separator$suffix';
  }

  String _name(Unit<Dimension> unit, Rational displayed) {
    if (label != null) return label!(unit, displayed, locale);
    final singular = displayed.abs() == Rational.one;
    final translated = locale.split('_').first == 'pt'
        ? _portuguese[unit]
        : null;
    return switch (translated) {
      (final one, final many) => singular ? one : many,
      null => singular ? unit.name : unit.plural,
    };
  }
}

final _portuguese = <Unit<Dimension>, (String, String)>{
  Units.gram: ('grama', 'gramas'),
  Units.kilogram: ('quilograma', 'quilogramas'),
  Units.milligram: ('miligrama', 'miligramas'),
  Units.microgram: ('micrograma', 'microgramas'),
  Units.pound: ('libra', 'libras'),
  Units.ounce: ('onça', 'onças'),
  Units.meter: ('metro', 'metros'),
  Units.centimeter: ('centímetro', 'centímetros'),
  Units.kilometer: ('quilômetro', 'quilômetros'),
  Units.inch: ('polegada', 'polegadas'),
  Units.foot: ('pé', 'pés'),
  Units.liter: ('litro', 'litros'),
  Units.milliliter: ('mililitro', 'mililitros'),
  Units.metricCup: ('xícara métrica', 'xícaras métricas'),
  Units.kilocalorie: ('quilocaloria', 'quilocalorias'),
  Units.second: ('segundo', 'segundos'),
  Units.minute: ('minuto', 'minutos'),
  Units.hour: ('hora', 'horas'),
  Units.day: ('dia', 'dias'),
  Units.item: ('unidade', 'unidades'),
};
