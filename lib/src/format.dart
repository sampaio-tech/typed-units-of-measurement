part of '../typed_units_of_measurement.dart';

enum UnitDisplay { symbol, name, identifier, compact, numberOnly }

typedef UnitPattern =
    String? Function(
      Unit<Dimension> unit,
      Cardinal cardinal,
      UnitWidth width,
      String locale,
    );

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

  late final _displayDigits = LocaleDigits(
    zero,
    decimal,
    group,
    '-',
    primary,
    secondary,
    1,
  );

  String display(String ascii, bool grouping) =>
      _displayDigits.display(ascii, grouping);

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
  }) : _numbers = _LocaleNumbers(locale),
       _catalog = null,
       width = UnitWidth.long,
       pattern = null {
    RangeError.checkValueInInterval(fractionDigits, 0, 128);
  }

  MeasurementFormatter.localized(
    UnitLocale? catalog, {
    this.fractionDigits = 2,
    this.trimZeros = true,
    this.grouping = false,
    this.rounding = Rounding.halfAwayFromZero,
    this.display = UnitDisplay.name,
    this.width = UnitWidth.long,
    this.label,
    this.pattern,
    this.separator = ' ',
  }) : _catalog = catalog,
       _numbers = catalog == null ? _LocaleNumbers('en_US') : null {
    RangeError.checkValueInInterval(fractionDigits, 0, 128);
  }

  final _LocaleNumbers? _numbers;
  final UnitLocale? _catalog;
  final UnitWidth width;
  final UnitPattern? pattern;
  String get locale => _catalog?.tag ?? _numbers!.format.locale;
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
    final catalog = _catalog;
    final number =
        catalog?.number(ascii, grouping: grouping) ??
        _numbers!.display(ascii, grouping);
    final unit = quantity.unit;
    if (display == UnitDisplay.name && catalog != null && label == null) {
      final category = catalog.cardinal(ascii);
      String? select(Cardinal form) =>
          pattern?.call(unit, form, width, locale) ??
          (identical(UnitCatalog.standard.byId(unit.id), unit)
              ? catalog.pattern(unit.id, width, form)
              : null);
      final template = select(category);
      if (template != null) {
        if (template.contains('{0}')) return template.replaceAll('{0}', number);
        if (!ascii.startsWith('-')) return template;
        final explicit = select(Cardinal.other);
        return explicit != null && explicit.contains('{0}')
            ? explicit.replaceAll('{0}', number)
            : '$number$separator$template';
      }
    }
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
    final translated = _catalog == null && locale.split('_').first == 'pt'
        ? _portuguese[unit]
        : null;
    return switch (translated) {
      (final one, final many) => singular ? one : many,
      null => singular ? unit.name : unit.plural,
    };
  }
}

final _portuguese = Map<Unit<Dimension>, (String, String)>.unmodifiable({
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
});
