part of '../typed_units_of_measurement.dart';

enum KitchenSystem { usCustomary, nutritionLabel, metric, australian, imperial }

typedef _Options = Map<KitchenSystem, LinearUnit<Volume>>;

final _kitchen = _kitchenOptions();

Map<String, _Options> _kitchenOptions() {
  final aliases = <String, _Options>{};
  void add(List<String> names, _Options options) {
    for (final name in names) {
      aliases[name] = options;
    }
  }

  add(
    ['cup', 'cups', 'xícara', 'xícaras', 'xicara', 'xicaras'],
    {
      KitchenSystem.usCustomary: Units.usCup,
      KitchenSystem.nutritionLabel: Units.labelCup,
      KitchenSystem.metric: Units.metricCup,
      KitchenSystem.australian: Units.metricCup,
    },
  );
  add(
    ['tbsp', 'tablespoon', 'tablespoons', 'colher de sopa', 'colheres de sopa'],
    {
      KitchenSystem.usCustomary: Units.usTablespoon,
      KitchenSystem.nutritionLabel: Units.metricTablespoon,
      KitchenSystem.metric: Units.metricTablespoon,
      KitchenSystem.australian: Units.australianTablespoon,
    },
  );
  add(
    ['tsp', 'teaspoon', 'teaspoons', 'colher de chá', 'colheres de chá'],
    {
      KitchenSystem.usCustomary: Units.usTeaspoon,
      KitchenSystem.nutritionLabel: Units.metricTeaspoon,
      KitchenSystem.metric: Units.metricTeaspoon,
      KitchenSystem.australian: Units.metricTeaspoon,
    },
  );
  add(
    ['fl oz', 'fl. oz.', 'floz', 'fluid ounce', 'fluid ounces'],
    {
      KitchenSystem.usCustomary: Units.usFluidOunce,
      KitchenSystem.imperial: Units.imperialFluidOunce,
      KitchenSystem.nutritionLabel: Units.labelFluidOunce,
    },
  );
  add(
    ['gal', 'gallon', 'gallons'],
    {
      KitchenSystem.usCustomary: Units.usGallon,
      KitchenSystem.imperial: Units.imperialGallon,
    },
  );
  add(
    ['qt', 'quart', 'quarts'],
    {
      KitchenSystem.usCustomary: Units.usQuart,
      KitchenSystem.imperial: Units.imperialQuart,
    },
  );
  add(
    ['pt', 'pint', 'pints'],
    {
      KitchenSystem.usCustomary: Units.usPint,
      KitchenSystem.imperial: Units.imperialPint,
    },
  );
  return aliases;
}

final class UnitCatalog {
  UnitCatalog._(
    this._identifiers,
    this._tokens,
    this._names,
    this._byDimension,
  );

  static final standard = switch (create(Units._standard())) {
    Success(:final value) => value,
    Failure(:final error) => throw StateError(error.toString()),
  };

  final Map<String, Unit<Dimension>> _identifiers;
  final Map<String, Unit<Dimension>> _tokens;
  final Map<String, Unit<Dimension>> _names;
  final Map<Dimension, List<Unit<Dimension>>> _byDimension;

  Iterable<Unit<Dimension>> get units => _identifiers.values;
  Unit<Dimension>? byId(String id) => _identifiers[id];

  MeasurementResult<LinearUnit<Kind>> primaryFor<Kind extends Dimension>(
    Kind dimension,
  ) => switch (byId(dimension.primaryId)) {
    LinearUnit<Kind> unit when unit.dimension == dimension => Success(unit),
    _ => _failure(MeasurementErrorCode.unknownUnit, dimension.primaryId),
  };

  Iterable<LinearUnit<Kind>> unitsFor<Kind extends Dimension>(
    Kind dimension, {
    UnitSystem? system,
  }) => (_byDimension[dimension] ?? const <Unit<Dimension>>[])
      .whereType<LinearUnit<Kind>>()
      .where((unit) => system == null || unit.system == system);

  static MeasurementResult<UnitCatalog> create(
    Iterable<Unit<Dimension>> units,
  ) {
    final identifiers = <String, Unit<Dimension>>{};
    final tokens = <String, Unit<Dimension>>{};
    final names = <String, Unit<Dimension>>{};
    final byDimension = <Dimension, List<Unit<Dimension>>>{};
    final primaryDimensions = <String, Dimension>{};
    for (final unit in units) {
      final dimension = unit.dimension;
      if (primaryDimensions.putIfAbsent(dimension.primaryId, () => dimension) !=
          dimension) {
        return _failure(
          MeasurementErrorCode.conflictingDefinition,
          dimension.primaryId,
        );
      }
      if (identifiers.containsKey(unit.id)) {
        return _failure(MeasurementErrorCode.conflictingDefinition, unit.id);
      }
      identifiers[unit.id] = unit;
      (byDimension[dimension] ??= []).add(unit);
      for (final token in [unit.id, unit.symbol, ...unit.aliases]) {
        if (tokens.putIfAbsent(token, () => unit) != unit ||
            (names[token.toLowerCase()] ?? unit) != unit) {
          return _failure(MeasurementErrorCode.conflictingDefinition, token);
        }
      }
      for (final name in [unit.name.toLowerCase(), unit.plural.toLowerCase()]) {
        if (names.putIfAbsent(name, () => unit) != unit) {
          return _failure(MeasurementErrorCode.conflictingDefinition, name);
        }
      }
    }
    for (final entry in tokens.entries) {
      final named = names[entry.key.toLowerCase()];
      if (named != null && named != entry.value) {
        return _failure(MeasurementErrorCode.conflictingDefinition, entry.key);
      }
    }
    for (final entry in primaryDimensions.entries) {
      final candidate = identifiers[entry.key];
      if (candidate != null &&
          (candidate.dimension != entry.value ||
              candidate is! LinearUnit<Dimension>)) {
        return _failure(MeasurementErrorCode.conflictingDefinition, entry.key);
      }
    }
    return Success(
      UnitCatalog._(
        Map.unmodifiable(identifiers),
        Map.unmodifiable(tokens),
        Map.unmodifiable(names),
        Map.unmodifiable(
          byDimension.map(
            (dimension, list) =>
                MapEntry(dimension, List<Unit<Dimension>>.unmodifiable(list)),
          ),
        ),
      ),
    );
  }

  MeasurementResult<UnitCatalog> adding(Iterable<Unit<Dimension>> additions) =>
      create(units.followedBy(additions));

  MeasurementResult<Unit<Dimension>> resolve(
    String token, {
    KitchenSystem? kitchen,
  }) {
    final key = token.trim();
    final exact = _tokens[key];
    if (exact != null) return Success(exact);
    final normalized = key.toLowerCase();
    final unit = _names[normalized];
    if (unit != null) return Success(unit);
    if ((normalized == 'calorie' || normalized == 'calories') &&
        identical(_identifiers['cal'], Units.calorie) &&
        identical(_identifiers['kcal'], Units.kilocalorie)) {
      if (kitchen == KitchenSystem.nutritionLabel) {
        return Success(Units.kilocalorie);
      }
      return Failure(
        MeasurementError(
          MeasurementErrorCode.ambiguousUnit,
          token: key,
          candidates: const ['cal', 'kcal'],
        ),
      );
    }
    final options = _kitchen[normalized];
    if (options == null) return _failure(MeasurementErrorCode.unknownUnit, key);
    final candidates = options.values
        .where((candidate) => identical(_identifiers[candidate.id], candidate))
        .toSet();
    if (candidates.isEmpty) {
      return _failure(MeasurementErrorCode.unknownUnit, key);
    }
    final selection = options[kitchen];
    if (selection != null && candidates.contains(selection)) {
      return Success(selection);
    }
    return Failure(
      MeasurementError(
        MeasurementErrorCode.ambiguousUnit,
        token: key,
        candidates: candidates.map((unit) => unit.id),
      ),
    );
  }
}
