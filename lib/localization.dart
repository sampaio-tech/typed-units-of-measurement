import 'src/cldr/routing.dart';
import 'src/locale_data.dart';

export 'typed_units_of_measurement.dart';
export 'src/locale_data.dart' show UnitLanguage;

final class UnitLocalizations {
  UnitLocalizations(Iterable<UnitLanguage> languages)
    : _locales = Map.unmodifiable({
        for (final language in languages)
          for (final data in language.locales) data.tag.toLowerCase(): data,
      });

  final Map<String, UnitLocale> _locales;

  UnitLocale? lookup(String locale) {
    final tag = locale.trim().toLowerCase().replaceAll('_', '-');
    final parts = (languageAliases[tag] ?? tag).split('-');
    final language = (languageAliases[parts.first] ?? parts.first).split('-');
    String? script;
    String? region;
    final variants = <String>[];
    for (final part in [...language.skip(1), ...parts.skip(1)]) {
      if (part.isEmpty) return null;
      if (part.length == 1) break;
      if (part.length == 4 && _script.hasMatch(part)) {
        script = scriptAliases[part] ?? part;
      } else if (_region.hasMatch(part)) {
        region = regionAliases[part] ?? part;
      } else {
        variants.add(part);
      }
    }

    final base = language.first;
    final direct = [base, ?script, ?region, ...variants].join('-');
    if (_locales[direct] case final data?) return data;
    final inferred = likelyScripts['$base-$region'] ?? likelyScripts[base];
    final writing = script ?? inferred;
    if (writing != null && region != null) {
      final expanded = [base, writing, region, ...variants].join('-');
      if (_locales[expanded] case final data?) return data;
    }
    var candidate = [
      base,
      if (writing != likelyScripts[base] ||
          _locales.containsKey('$base-$writing'))
        ?writing,
      ?region,
      ...variants,
    ].join('-');
    while (candidate != 'und') {
      if (_locales[candidate] case final data?) return data;
      if (localeParents[candidate] case final parent?) {
        candidate = parent;
      } else {
        final split = candidate.lastIndexOf('-');
        if (split < 0) break;
        candidate = candidate.substring(0, split);
      }
    }
    return null;
  }

  static final _script = RegExp(r'^[a-z]{4}$');
  static final _region = RegExp(r'^(?:[a-z]{2}|[0-9]{3})$');
}
