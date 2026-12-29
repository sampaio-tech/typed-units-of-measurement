import 'dart:convert';

enum UnitWidth { long, short, narrow }

enum Cardinal { zero, one, two, few, many, other }

enum Operand { n, i, v, f, t, e }

final class PluralDigits {
  PluralDigits(String decimal) : _parts = decimal.split('.');

  final List<String> _parts;
  late final _integer = BigInt.parse(_parts.first).abs();
  late final _fraction = _parts.length == 1 ? '' : _parts.last;
  late final _visible = BigInt.from(_fraction.length);
  late final _numerator = _fraction.isEmpty
      ? BigInt.zero
      : BigInt.parse(_fraction);
  late final _significant = _numerator == BigInt.zero
      ? BigInt.zero
      : BigInt.parse(_fraction.replaceFirst(_zeroSuffix, ''));

  static final _zeroSuffix = RegExp(r'0+$');

  bool matches(Operand operand, int modulus, List<int> ranges) {
    if (operand == Operand.n && _numerator != BigInt.zero) return false;
    final value = switch (operand) {
      Operand.n || Operand.i => _integer,
      Operand.v => _visible,
      Operand.f => _numerator,
      Operand.t => _significant,
      Operand.e => BigInt.zero,
    };
    final candidate = modulus == 0 ? value : value % BigInt.from(modulus);
    for (var index = 0; index < ranges.length; index += 2) {
      if (candidate >= BigInt.from(ranges[index]) &&
          candidate <= BigInt.from(ranges[index + 1])) {
        return true;
      }
    }
    return false;
  }
}

final class LocaleDigits {
  const LocaleDigits(
    this.zero,
    this.decimal,
    this.group,
    this.minus,
    this.primary,
    this.secondary,
    this.minimum,
  );

  final int zero;
  final String decimal;
  final String group;
  final String minus;
  final int primary;
  final int secondary;
  final int minimum;

  String display(String ascii, bool grouping) {
    final parts = ascii.split('.');
    final negative = ascii.startsWith('-');
    final whole = parts.first.substring(negative ? 1 : 0);
    final grouped = grouping && whole.length >= primary + minimum;
    final output = StringBuffer(negative ? minus : '');
    for (var index = 0; index < whole.length; index++) {
      final remaining = whole.length - index;
      if (grouped &&
          index > 0 &&
          remaining >= primary &&
          (remaining - primary) % secondary == 0) {
        output.write(group);
      }
      output.writeCharCode(zero + whole.codeUnitAt(index) - 48);
    }
    if (parts.length == 2) {
      output.write(decimal);
      for (final digit in parts.last.codeUnits) {
        output.writeCharCode(zero + digit - 48);
      }
    }
    return output.toString();
  }
}

final class _Forms {
  _Forms(this.other, this.alternates);
  final String other;
  final Map<Cardinal, String> alternates;

  factory _Forms.decode(Object? entry) => switch (entry) {
    String value => _Forms(value, const {}),
    {'other': final String other} when entry is Map<String, Object?> => _Forms(
      other,
      Map.unmodifiable({
        for (final category in Cardinal.values)
          if (entry[category.name] case final String pattern) category: pattern,
      }),
    ),
    _ => throw const FormatException('Invalid CLDR unit pattern'),
  };
}

final class PatternTable {
  PatternTable(this._encoded);
  final String _encoded;
  late final Map<String, List<_Forms>> _patterns = _decode();

  Map<String, List<_Forms>> _decode() {
    final entries = jsonDecode(_encoded) as Map<String, Object?>;
    return Map.unmodifiable(
      entries.map((id, widths) {
        if (widths is! List<Object?> ||
            widths.length != UnitWidth.values.length) {
          throw const FormatException('Invalid CLDR unit widths');
        }
        return MapEntry(
          id,
          List<_Forms>.unmodifiable(widths.map(_Forms.decode)),
        );
      }),
    );
  }
}

final class UnitLocale {
  UnitLocale(this.tag, this._digits, this._rule, this._table);

  final String tag;
  final LocaleDigits _digits;
  final Cardinal Function(PluralDigits) _rule;
  final PatternTable _table;

  static final _decimal = RegExp(r'^-?[0-9]+(?:\.[0-9]+)?$');

  String _checked(String decimal) {
    if (!_decimal.hasMatch(decimal)) {
      throw const FormatException('Expected a fixed ASCII decimal');
    }
    return decimal;
  }

  Cardinal cardinal(String decimal) => _rule(PluralDigits(_checked(decimal)));

  String number(String decimal, {bool grouping = false}) =>
      _digits.display(_checked(decimal), grouping);

  String? pattern(String id, UnitWidth width, Cardinal cardinal) {
    final forms = _table._patterns[id]?[width.index];
    return forms?.alternates[cardinal] ?? forms?.other;
  }
}

final class UnitLanguage {
  UnitLanguage(this.language, Iterable<UnitLocale> locales)
    : locales = List.unmodifiable(locales);

  final String language;
  final List<UnitLocale> locales;
}
