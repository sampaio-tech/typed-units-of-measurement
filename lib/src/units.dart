part of '../typed_units_of_measurement.dart';

enum SiPrefix {
  quecto('q', -30),
  ronto('r', -27),
  yocto('y', -24),
  zepto('z', -21),
  atto('a', -18),
  femto('f', -15),
  pico('p', -12),
  nano('n', -9),
  micro('µ', -6),
  milli('m', -3),
  centi('c', -2),
  deci('d', -1),
  deca('da', 1),
  hecto('h', 2),
  kilo('k', 3),
  mega('M', 6),
  giga('G', 9),
  tera('T', 12),
  peta('P', 15),
  exa('E', 18),
  zetta('Z', 21),
  yotta('Y', 24),
  ronna('R', 27),
  quetta('Q', 30);

  const SiPrefix(this.symbol, this.exponent);
  final String symbol;
  final int exponent;
  Rational get factor => Rational.fromInt(10).pow(exponent);
  LinearUnit<Kind> apply<Kind extends Dimension>(LinearUnit<Kind> unit) {
    final symbolId = '$symbol${unit.id}';
    return unit.scaled(
      id: symbolId,
      name: '$name${unit.name}',
      plural: '$name${unit.plural}',
      multiple: factor,
      aliases: [
        if (this == micro) ...['u${unit.id}', 'μ${unit.id}'],
        if (unit == Units.liter) ...[
          '${symbol}l',
          '${name}litre',
          '${name}litres',
        ],
        if (unit == Units.meter) ...['${name}metre', '${name}metres'],
        if (symbolId == 'kg') ...[
          'quilo',
          'quilos',
          'quilograma',
          'quilogramas',
        ],
        if (symbolId == 'mg') ...['miligrama', 'miligramas'],
        if (symbolId == 'µg') ...['mcg', 'micrograma', 'microgramas'],
        if (symbolId == 'mL') ...['mililitro', 'mililitros'],
        if (symbolId == 'µL') ...['ul', 'μl'],
        if (symbolId == 'cm') ...['centímetro', 'centímetros'],
        if (symbolId == 'km') ...['quilômetro', 'quilômetros'],
      ],
    );
  }
}

abstract final class Units {
  static final gram = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'g',
    name: 'gram',
    factor: Rational.parse('0.001'),
    aliases: const ['grama', 'gramas'],
    system: UnitSystem.metric,
  );
  static final meter = LinearUnit<Length>(
    dimension: const Length(),
    id: 'm',
    name: 'meter',
    factor: Rational.one,
    aliases: const ['metre', 'metres', 'metro', 'metros'],
    system: UnitSystem.metric,
  );
  static final second = LinearUnit<Time>(
    dimension: const Time(),
    id: 's',
    name: 'second',
    factor: Rational.one,
    aliases: const ['sec', 'segundo', 'segundos'],
    system: UnitSystem.metric,
  );
  static final ampere = LinearUnit<ElectricCurrent>(
    dimension: const ElectricCurrent(),
    id: 'A',
    name: 'ampere',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final mole = LinearUnit<AmountOfSubstance>(
    dimension: const AmountOfSubstance(),
    id: 'mol',
    name: 'mole',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final candela = LinearUnit<LuminousIntensity>(
    dimension: const LuminousIntensity(),
    id: 'cd',
    name: 'candela',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final radian = LinearUnit<Angle>(
    dimension: const Angle(),
    id: 'rad',
    name: 'radian',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final bit = LinearUnit<Information>(
    dimension: const Information(),
    id: 'bit',
    name: 'bit',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final hertz = LinearUnit<Frequency>(
    dimension: const Frequency(),
    id: 'Hz',
    name: 'hertz',
    factor: Rational.one,
    plural: 'hertz',
    system: UnitSystem.metric,
  );
  static final newton = LinearUnit<Force>(
    dimension: const Force(),
    id: 'N',
    name: 'newton',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final pascal = LinearUnit<Pressure>(
    dimension: const Pressure(),
    id: 'Pa',
    name: 'pascal',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final joule = LinearUnit<Energy>(
    dimension: const Energy(),
    id: 'J',
    name: 'joule',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final watt = LinearUnit<Power>(
    dimension: const Power(),
    id: 'W',
    name: 'watt',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final coulomb = LinearUnit<Charge>(
    dimension: const Charge(),
    id: 'C',
    name: 'coulomb',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final volt = LinearUnit<Voltage>(
    dimension: const Voltage(),
    id: 'V',
    name: 'volt',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final ohm = LinearUnit<Resistance>(
    dimension: const Resistance(),
    id: 'Ω',
    name: 'ohm',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final farad = LinearUnit<Capacitance>(
    dimension: const Capacitance(),
    id: 'F',
    name: 'farad',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final siemens = LinearUnit<Conductance>(
    dimension: const Conductance(),
    id: 'S',
    name: 'siemens',
    factor: Rational.one,
    plural: 'siemens',
    system: UnitSystem.metric,
  );
  static final weber = LinearUnit<MagneticFlux>(
    dimension: const MagneticFlux(),
    id: 'Wb',
    name: 'weber',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final tesla = LinearUnit<MagneticFluxDensity>(
    dimension: const MagneticFluxDensity(),
    id: 'T',
    name: 'tesla',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final henry = LinearUnit<Inductance>(
    dimension: const Inductance(),
    id: 'H',
    name: 'henry',
    factor: Rational.one,
    plural: 'henries',
    system: UnitSystem.metric,
  );
  static final katal = LinearUnit<CatalyticActivity>(
    dimension: const CatalyticActivity(),
    id: 'kat',
    name: 'katal',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final steradian = LinearUnit<SolidAngle>(
    dimension: const SolidAngle(),
    id: 'sr',
    name: 'steradian',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final lumen = LinearUnit<LuminousFlux>(
    dimension: const LuminousFlux(),
    id: 'lm',
    name: 'lumen',
    factor: Rational.one,
    system: UnitSystem.metric,
  );
  static final lux = LinearUnit<Illuminance>(
    dimension: const Illuminance(),
    id: 'lx',
    name: 'lux',
    factor: Rational.one,
    plural: 'lux',
    system: UnitSystem.metric,
  );
  static final liter = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'L',
    name: 'liter',
    factor: Rational.parse('0.001'),
    aliases: const ['l', 'litre', 'litres', 'litro', 'litros'],
    system: UnitSystem.metric,
  );
  static final byte = LinearUnit<Information>(
    dimension: const Information(),
    id: 'B',
    name: 'byte',
    factor: Rational.parse('8'),
    system: UnitSystem.metric,
  );
  static final electronVolt = LinearUnit<Energy>(
    dimension: const Energy(),
    id: 'eV',
    name: 'electron volt',
    factor: Rational.parse('1.602176634e-19'),
    system: UnitSystem.metric,
  );
  static final wattHour = LinearUnit<Energy>(
    dimension: const Energy(),
    id: 'Wh',
    name: 'watt hour',
    factor: Rational.parse('3600'),
    system: UnitSystem.metric,
  );
  static final squareMeter = LinearUnit<Area>(
    dimension: const Area(),
    id: 'm²',
    name: 'square meter',
    factor: Rational.one,
    aliases: const ['m2', 'm^2', 'square metre', 'square metres'],
    system: UnitSystem.metric,
  );
  static final cubicMeter = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'm³',
    name: 'cubic meter',
    factor: Rational.one,
    aliases: const ['m3', 'm^3', 'cubic metre', 'cubic metres'],
    system: UnitSystem.metric,
  );
  static final meterPerSecond = LinearUnit<Speed>(
    dimension: const Speed(),
    id: 'm/s',
    name: 'meter per second',
    factor: Rational.one,
    plural: 'meters per second',
    system: UnitSystem.metric,
  );
  static final meterPerSecondSquared = LinearUnit<Acceleration>(
    dimension: const Acceleration(),
    id: 'm/s²',
    name: 'meter per second squared',
    factor: Rational.one,
    plural: 'meters per second squared',
    aliases: const ['m/s2', 'm/s^2'],
    system: UnitSystem.metric,
  );
  static final kilogramPerCubicMeter = LinearUnit<Density>(
    dimension: const Density(),
    id: 'kg/m³',
    name: 'kilogram per cubic meter',
    factor: Rational.one,
    plural: 'kilograms per cubic meter',
    aliases: const ['kg/m3', 'kg/m^3'],
    system: UnitSystem.metric,
  );
  static final cubicMeterPerSecond = LinearUnit<FlowRate>(
    dimension: const FlowRate(),
    id: 'm³/s',
    name: 'cubic meter per second',
    factor: Rational.one,
    plural: 'cubic meters per second',
    aliases: const ['m3/s'],
    system: UnitSystem.metric,
  );
  static final bitPerSecond = LinearUnit<DataRate>(
    dimension: const DataRate(),
    id: 'bit/s',
    name: 'bit per second',
    factor: Rational.one,
    plural: 'bits per second',
    aliases: const ['bps'],
    system: UnitSystem.metric,
  );
  static final joulePerKilogram = LinearUnit<EnergyPerMass>(
    dimension: const EnergyPerMass(),
    id: 'J/kg',
    name: 'joule per kilogram',
    factor: Rational.one,
    plural: 'joules per kilogram',
    system: UnitSystem.metric,
  );
  static final molePerCubicMeter = LinearUnit<MolarConcentration>(
    dimension: const MolarConcentration(),
    id: 'mol/m³',
    name: 'mole per cubic meter',
    factor: Rational.one,
    plural: 'moles per cubic meter',
    aliases: const ['mol/m3'],
    system: UnitSystem.metric,
  );
  static final pascalSecond = LinearUnit<DynamicViscosity>(
    dimension: const DynamicViscosity(),
    id: 'Pa·s',
    name: 'pascal second',
    factor: Rational.one,
    aliases: const ['Pa s'],
    system: UnitSystem.metric,
  );
  static final squareMeterPerSecond = LinearUnit<KinematicViscosity>(
    dimension: const KinematicViscosity(),
    id: 'm²/s',
    name: 'square meter per second',
    factor: Rational.one,
    plural: 'square meters per second',
    aliases: const ['m2/s'],
    system: UnitSystem.metric,
  );
  static final item = LinearUnit<Count>(
    dimension: const Count(),
    id: 'item',
    name: 'item',
    factor: Rational.one,
    aliases: const ['piece', 'pieces', 'unidade', 'unidades'],
    system: UnitSystem.other,
  );
  static final dozen = LinearUnit<Count>(
    dimension: const Count(),
    id: 'doz',
    name: 'dozen',
    factor: Rational.parse('12'),
    plural: 'dozen',
    aliases: const ['dozens'],
    system: UnitSystem.other,
  );
  static final one = LinearUnit<Unity>(
    dimension: const Unity(),
    id: 'one',
    name: 'one',
    factor: Rational.one,
    plural: 'one',
    aliases: const ['unity'],
    system: UnitSystem.other,
  );
  static final percent = LinearUnit<Unity>(
    dimension: const Unity(),
    id: '%',
    name: 'percent',
    factor: Rational.parse('0.01'),
    plural: 'percent',
    aliases: const ['pct'],
    system: UnitSystem.other,
  );
  static final perMille = LinearUnit<Unity>(
    dimension: const Unity(),
    id: '‰',
    name: 'per mille',
    factor: Rational.parse('0.001'),
    plural: 'per mille',
    system: UnitSystem.other,
  );
  static final partsPerMillion = LinearUnit<Unity>(
    dimension: const Unity(),
    id: 'ppm',
    name: 'parts per million',
    factor: Rational.parse('1e-6'),
    plural: 'parts per million',
    system: UnitSystem.other,
  );
  static final tonne = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 't',
    name: 'tonne',
    factor: Rational.parse('1000'),
    aliases: const ['metric ton', 'metric tons'],
    system: UnitSystem.metric,
  );
  static final carat = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'ct',
    name: 'carat',
    factor: Rational.parse('0.0002'),
    system: UnitSystem.metric,
  );
  static final pound = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'lb',
    name: 'pound',
    factor: Rational.parse('0.45359237'),
    aliases: const ['lbs', 'libra', 'libras'],
    system: UnitSystem.usCustomary,
  );
  static final ounce = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'oz',
    name: 'ounce',
    factor: Rational.parse('0.028349523125'),
    aliases: const ['onza', 'onça', 'onças'],
    system: UnitSystem.usCustomary,
  );
  static final stone = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'st',
    name: 'stone',
    factor: Rational.parse('6.35029318'),
    plural: 'stone',
    aliases: const ['stones'],
    system: UnitSystem.imperial,
  );
  static final grain = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'gr',
    name: 'grain',
    factor: Rational.parse('0.00006479891'),
    system: UnitSystem.usCustomary,
  );
  static final troyOunce = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'oz_t',
    name: 'troy ounce',
    factor: Rational.parse('0.0311034768'),
    system: UnitSystem.other,
  );
  static final shortTon = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'ton_us',
    name: 'short ton',
    factor: Rational.parse('907.18474'),
    system: UnitSystem.usCustomary,
  );
  static final longTon = LinearUnit<Mass>(
    dimension: const Mass(),
    id: 'ton_imp',
    name: 'long ton',
    factor: Rational.parse('1016.0469088'),
    system: UnitSystem.imperial,
  );
  static final inch = LinearUnit<Length>(
    dimension: const Length(),
    id: 'in',
    name: 'inch',
    factor: Rational.parse('0.0254'),
    plural: 'inches',
    aliases: const ['″', 'pol', 'polegada', 'polegadas'],
    system: UnitSystem.usCustomary,
  );
  static final foot = LinearUnit<Length>(
    dimension: const Length(),
    id: 'ft',
    name: 'foot',
    factor: Rational.parse('0.3048'),
    plural: 'feet',
    aliases: const ['′', 'pé', 'pés'],
    system: UnitSystem.usCustomary,
  );
  static final yard = LinearUnit<Length>(
    dimension: const Length(),
    id: 'yd',
    name: 'yard',
    factor: Rational.parse('0.9144'),
    system: UnitSystem.usCustomary,
  );
  static final mile = LinearUnit<Length>(
    dimension: const Length(),
    id: 'mi',
    name: 'mile',
    factor: Rational.parse('1609.344'),
    system: UnitSystem.usCustomary,
  );
  static final nauticalMile = LinearUnit<Length>(
    dimension: const Length(),
    id: 'nmi',
    name: 'nautical mile',
    factor: Rational.parse('1852'),
    system: UnitSystem.other,
  );
  static final angstrom = LinearUnit<Length>(
    dimension: const Length(),
    id: 'Å',
    name: 'angstrom',
    factor: Rational.parse('1e-10'),
    aliases: const ['ångström', 'ångströms'],
    system: UnitSystem.other,
  );
  static final astronomicalUnit = LinearUnit<Length>(
    dimension: const Length(),
    id: 'au',
    name: 'astronomical unit',
    factor: Rational.parse('149597870700'),
    system: UnitSystem.other,
  );
  static final minute = LinearUnit<Time>(
    dimension: const Time(),
    id: 'min',
    name: 'minute',
    factor: Rational.parse('60'),
    aliases: const ['minuto', 'minutos'],
    system: UnitSystem.metric,
  );
  static final hour = LinearUnit<Time>(
    dimension: const Time(),
    id: 'h',
    name: 'hour',
    factor: Rational.parse('3600'),
    aliases: const ['hr', 'hrs', 'hora', 'horas'],
    system: UnitSystem.metric,
  );
  static final day = LinearUnit<Time>(
    dimension: const Time(),
    id: 'd',
    name: 'day',
    factor: Rational.parse('86400'),
    aliases: const ['dia', 'dias'],
    system: UnitSystem.metric,
  );
  static final week = LinearUnit<Time>(
    dimension: const Time(),
    id: 'wk',
    name: 'week',
    factor: Rational.parse('604800'),
    aliases: const ['semana', 'semanas'],
    system: UnitSystem.metric,
  );
  static final hectare = LinearUnit<Area>(
    dimension: const Area(),
    id: 'ha',
    name: 'hectare',
    factor: Rational.parse('10000'),
    system: UnitSystem.metric,
  );
  static final acre = LinearUnit<Area>(
    dimension: const Area(),
    id: 'acre',
    name: 'acre',
    factor: Rational.parse('4046.8564224'),
    system: UnitSystem.usCustomary,
  );
  static final squareInch = LinearUnit<Area>(
    dimension: const Area(),
    id: 'in²',
    name: 'square inch',
    factor: Rational.parse('0.00064516'),
    plural: 'square inches',
    aliases: const ['in2', 'in^2'],
    system: UnitSystem.usCustomary,
  );
  static final squareFoot = LinearUnit<Area>(
    dimension: const Area(),
    id: 'ft²',
    name: 'square foot',
    factor: Rational.parse('0.09290304'),
    plural: 'square feet',
    aliases: const ['ft2', 'ft^2'],
    system: UnitSystem.usCustomary,
  );
  static final squareYard = LinearUnit<Area>(
    dimension: const Area(),
    id: 'yd²',
    name: 'square yard',
    factor: Rational.parse('0.83612736'),
    aliases: const ['yd2'],
    system: UnitSystem.usCustomary,
  );
  static final squareMile = LinearUnit<Area>(
    dimension: const Area(),
    id: 'mi²',
    name: 'square mile',
    factor: Rational.parse('2589988.110336'),
    aliases: const ['mi2'],
    system: UnitSystem.usCustomary,
  );
  static final cubicInch = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'in³',
    name: 'cubic inch',
    factor: Rational.parse('0.000016387064'),
    plural: 'cubic inches',
    aliases: const ['in3'],
    system: UnitSystem.usCustomary,
  );
  static final cubicFoot = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'ft³',
    name: 'cubic foot',
    factor: Rational.parse('0.028316846592'),
    plural: 'cubic feet',
    aliases: const ['ft3'],
    system: UnitSystem.usCustomary,
  );
  static final cubicYard = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'yd³',
    name: 'cubic yard',
    factor: Rational.parse('0.764554857984'),
    aliases: const ['yd3'],
    system: UnitSystem.usCustomary,
  );
  static final usGallon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'gal_us',
    name: 'US gallon',
    factor: Rational.parse('0.003785411784'),
    aliases: const ['US gal', 'gal US'],
    system: UnitSystem.usCustomary,
  );
  static final usQuart = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'qt_us',
    name: 'US quart',
    factor: Rational.parse('0.000946352946'),
    aliases: const ['US qt'],
    system: UnitSystem.usCustomary,
  );
  static final usPint = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'pt_us',
    name: 'US pint',
    factor: Rational.parse('0.000473176473'),
    aliases: const ['US pt'],
    system: UnitSystem.usCustomary,
  );
  static final usCup = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'cup_us',
    name: 'US cup',
    factor: Rational.parse('0.0002365882365'),
    aliases: const ['US customary cup', 'US customary cups'],
    system: UnitSystem.usCustomary,
  );
  static final usFluidOunce = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'fl_oz_us',
    name: 'US fluid ounce',
    factor: Rational.parse('0.0000295735295625'),
    aliases: const ['US fl oz'],
    system: UnitSystem.usCustomary,
  );
  static final usTablespoon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'tbsp_us',
    name: 'US tablespoon',
    factor: Rational.parse('0.00001478676478125'),
    aliases: const ['US tbsp'],
    system: UnitSystem.usCustomary,
  );
  static final usTeaspoon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'tsp_us',
    name: 'US teaspoon',
    factor: Rational.parse('0.00000492892159375'),
    aliases: const ['US tsp'],
    system: UnitSystem.usCustomary,
  );
  static final imperialGallon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'gal_imp',
    name: 'imperial gallon',
    factor: Rational.parse('0.00454609'),
    aliases: const ['UK gallon', 'UK gallons'],
    system: UnitSystem.imperial,
  );
  static final imperialQuart = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'qt_imp',
    name: 'imperial quart',
    factor: Rational.parse('0.0011365225'),
    system: UnitSystem.imperial,
  );
  static final imperialPint = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'pt_imp',
    name: 'imperial pint',
    factor: Rational.parse('0.00056826125'),
    system: UnitSystem.imperial,
  );
  static final imperialFluidOunce = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'fl_oz_imp',
    name: 'imperial fluid ounce',
    factor: Rational.parse('0.0000284130625'),
    aliases: const ['UK fl oz'],
    system: UnitSystem.imperial,
  );
  static final metricCup = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'cup_metric',
    name: 'metric cup',
    factor: Rational.parse('0.00025'),
    aliases: const ['xícara métrica', 'xícaras métricas'],
    system: UnitSystem.metric,
  );
  static final metricTablespoon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'tbsp_metric',
    name: 'metric tablespoon',
    factor: Rational.parse('0.000015'),
    system: UnitSystem.metric,
  );
  static final metricTeaspoon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'tsp_metric',
    name: 'metric teaspoon',
    factor: Rational.parse('0.000005'),
    system: UnitSystem.metric,
  );
  static final australianTablespoon = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'tbsp_au',
    name: 'australian tablespoon',
    factor: Rational.parse('0.00002'),
    system: UnitSystem.australian,
  );
  static final labelCup = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'cup_label',
    name: 'label cup',
    factor: Rational.parse('0.00024'),
    aliases: const ['US label cup', 'US label cups'],
    system: UnitSystem.nutritionLabel,
  );
  static final labelFluidOunce = LinearUnit<Volume>(
    dimension: const Volume(),
    id: 'fl_oz_label',
    name: 'label fluid ounce',
    factor: Rational.parse('0.00003'),
    system: UnitSystem.nutritionLabel,
  );
  static final kilometerPerHour = LinearUnit<Speed>(
    dimension: const Speed(),
    id: 'km/h',
    name: 'kilometer per hour',
    factor: Rational.fromInt(5, 18),
    plural: 'kilometers per hour',
    aliases: const ['kph', 'kmph'],
    system: UnitSystem.metric,
  );
  static final milePerHour = LinearUnit<Speed>(
    dimension: const Speed(),
    id: 'mph',
    name: 'mile per hour',
    factor: Rational.parse('0.44704'),
    plural: 'miles per hour',
    aliases: const ['mi/h'],
    system: UnitSystem.usCustomary,
  );
  static final knot = LinearUnit<Speed>(
    dimension: const Speed(),
    id: 'kn',
    name: 'knot',
    factor: Rational.fromInt(463, 900),
    aliases: const ['kt'],
    system: UnitSystem.other,
  );
  static final standardGravity = LinearUnit<Acceleration>(
    dimension: const Acceleration(),
    id: 'g0',
    name: 'standard gravity',
    factor: Rational.parse('9.80665'),
    plural: 'standard gravities',
    aliases: const ['g₀'],
    system: UnitSystem.other,
  );
  static final gramPerMilliliter = LinearUnit<Density>(
    dimension: const Density(),
    id: 'g/mL',
    name: 'gram per milliliter',
    factor: Rational.parse('1000'),
    plural: 'grams per milliliter',
    aliases: const ['g/ml', 'g/cm³', 'g/cm3'],
    system: UnitSystem.metric,
  );
  static final gramPerLiter = LinearUnit<Density>(
    dimension: const Density(),
    id: 'g/L',
    name: 'gram per liter',
    factor: Rational.one,
    plural: 'grams per liter',
    aliases: const ['g/l', 'mg/mL'],
    system: UnitSystem.metric,
  );
  static final milligramPerLiter = LinearUnit<Density>(
    dimension: const Density(),
    id: 'mg/L',
    name: 'milligram per liter',
    factor: Rational.parse('0.001'),
    plural: 'milligrams per liter',
    aliases: const ['mg/l'],
    system: UnitSystem.metric,
  );
  static final literPerSecond = LinearUnit<FlowRate>(
    dimension: const FlowRate(),
    id: 'L/s',
    name: 'liter per second',
    factor: Rational.parse('0.001'),
    plural: 'liters per second',
    system: UnitSystem.metric,
  );
  static final literPerMinute = LinearUnit<FlowRate>(
    dimension: const FlowRate(),
    id: 'L/min',
    name: 'liter per minute',
    factor: Rational.fromInt(1, 60000),
    plural: 'liters per minute',
    system: UnitSystem.metric,
  );
  static final literPerHour = LinearUnit<FlowRate>(
    dimension: const FlowRate(),
    id: 'L/h',
    name: 'liter per hour',
    factor: Rational.fromInt(1, 3600000),
    plural: 'liters per hour',
    system: UnitSystem.metric,
  );
  static final bar = LinearUnit<Pressure>(
    dimension: const Pressure(),
    id: 'bar',
    name: 'bar',
    factor: Rational.parse('100000'),
    plural: 'bar',
    aliases: const ['bars'],
    system: UnitSystem.other,
  );
  static final standardAtmosphere = LinearUnit<Pressure>(
    dimension: const Pressure(),
    id: 'atm',
    name: 'standard atmosphere',
    factor: Rational.parse('101325'),
    system: UnitSystem.other,
  );
  static final torr = LinearUnit<Pressure>(
    dimension: const Pressure(),
    id: 'Torr',
    name: 'torr',
    factor: Rational.fromInt(101325, 760),
    plural: 'torr',
    system: UnitSystem.other,
  );
  static final calorie = LinearUnit<Energy>(
    dimension: const Energy(),
    id: 'cal',
    name: 'thermochemical calorie',
    factor: Rational.parse('4.184'),
    system: UnitSystem.other,
  );
  static final kilocalorie = LinearUnit<Energy>(
    dimension: const Energy(),
    id: 'kcal',
    name: 'kilocalorie',
    factor: Rational.parse('4184'),
    aliases: const [
      'Cal',
      'Calorie',
      'Calories',
      'food calorie',
      'food calories',
      'quilocaloria',
      'quilocalorias',
    ],
    system: UnitSystem.other,
  );
  static final kilocaloriePerGram = LinearUnit<EnergyPerMass>(
    dimension: const EnergyPerMass(),
    id: 'kcal/g',
    name: 'kilocalorie per gram',
    factor: Rational.parse('4184000'),
    plural: 'kilocalories per gram',
    system: UnitSystem.other,
  );
  static final kilojoulePerGram = LinearUnit<EnergyPerMass>(
    dimension: const EnergyPerMass(),
    id: 'kJ/g',
    name: 'kilojoule per gram',
    factor: Rational.parse('1000000'),
    plural: 'kilojoules per gram',
    system: UnitSystem.metric,
  );
  static final molePerLiter = LinearUnit<MolarConcentration>(
    dimension: const MolarConcentration(),
    id: 'mol/L',
    name: 'mole per liter',
    factor: Rational.parse('1000'),
    plural: 'moles per liter',
    system: UnitSystem.metric,
  );
  static final millimolePerLiter = LinearUnit<MolarConcentration>(
    dimension: const MolarConcentration(),
    id: 'mmol/L',
    name: 'millimole per liter',
    factor: Rational.one,
    plural: 'millimoles per liter',
    system: UnitSystem.metric,
  );
  static final poise = LinearUnit<DynamicViscosity>(
    dimension: const DynamicViscosity(),
    id: 'P',
    name: 'poise',
    factor: Rational.parse('0.1'),
    plural: 'poise',
    system: UnitSystem.other,
  );
  static final stokes = LinearUnit<KinematicViscosity>(
    dimension: const KinematicViscosity(),
    id: 'St',
    name: 'stokes',
    factor: Rational.parse('0.0001'),
    plural: 'stokes',
    system: UnitSystem.other,
  );
  static final kelvinInterval = LinearUnit<Temperature>(
    dimension: const Temperature(),
    id: 'ΔK',
    name: 'kelvin interval',
    factor: Rational.one,
    aliases: const ['delta K'],
    system: UnitSystem.metric,
  );
  static final celsiusInterval = LinearUnit<Temperature>(
    dimension: const Temperature(),
    id: 'Δ°C',
    name: 'celsius interval',
    factor: Rational.one,
    aliases: const ['delta C'],
    system: UnitSystem.metric,
  );
  static final fahrenheitInterval = LinearUnit<Temperature>(
    dimension: const Temperature(),
    id: 'Δ°F',
    name: 'fahrenheit interval',
    factor: Rational.fromInt(5, 9),
    aliases: const ['delta F'],
    system: UnitSystem.usCustomary,
  );
  static final rankineInterval = LinearUnit<Temperature>(
    dimension: const Temperature(),
    id: 'Δ°R',
    name: 'rankine interval',
    factor: Rational.fromInt(5, 9),
    aliases: const ['delta R'],
    system: UnitSystem.other,
  );
  static final kilogram = SiPrefix.kilo.apply(gram);
  static final milligram = SiPrefix.milli.apply(gram);
  static final microgram = SiPrefix.micro.apply(gram);
  static final centigram = SiPrefix.centi.apply(gram);
  static final decigram = SiPrefix.deci.apply(gram);
  static final hectogram = SiPrefix.hecto.apply(gram);
  static final nanogram = SiPrefix.nano.apply(gram);
  static final megagram = SiPrefix.mega.apply(gram);
  static final kilometer = SiPrefix.kilo.apply(meter);
  static final centimeter = SiPrefix.centi.apply(meter);
  static final millimeter = SiPrefix.milli.apply(meter);
  static final micrometer = SiPrefix.micro.apply(meter);
  static final nanometer = SiPrefix.nano.apply(meter);
  static final milliliter = SiPrefix.milli.apply(liter);
  static final centiliter = SiPrefix.centi.apply(liter);
  static final deciliter = SiPrefix.deci.apply(liter);
  static final microliter = SiPrefix.micro.apply(liter);
  static final kiloliter = SiPrefix.kilo.apply(liter);
  static final millisecond = SiPrefix.milli.apply(second);
  static final microsecond = SiPrefix.micro.apply(second);
  static final nanosecond = SiPrefix.nano.apply(second);
  static final kilojoule = SiPrefix.kilo.apply(joule);
  static final megajoule = SiPrefix.mega.apply(joule);
  static final kilowatt = SiPrefix.kilo.apply(watt);
  static final megawatt = SiPrefix.mega.apply(watt);
  static final milliwatt = SiPrefix.milli.apply(watt);
  static final millivolt = SiPrefix.milli.apply(volt);
  static final milliampere = SiPrefix.milli.apply(ampere);
  static final kilopascal = SiPrefix.kilo.apply(pascal);
  static final hectopascal = SiPrefix.hecto.apply(pascal);
  static final megapascal = SiPrefix.mega.apply(pascal);
  static final millimole = SiPrefix.milli.apply(mole);
  static final gigabyte = SiPrefix.giga.apply(byte);
  static final megabyte = SiPrefix.mega.apply(byte);
  static final kilobyte = SiPrefix.kilo.apply(byte);
  static final megabit = SiPrefix.mega.apply(bit);
  static final gigabit = SiPrefix.giga.apply(bit);
  static final kilohertz = SiPrefix.kilo.apply(hertz);
  static final megahertz = SiPrefix.mega.apply(hertz);
  static final gigahertz = SiPrefix.giga.apply(hertz);
  static final kilowattHour = SiPrefix.kilo.apply(wattHour);
  static final degree = radian.scaled(
    id: '°',
    name: 'degree',
    multiple: Rational.parse(math.pi.toString()) / Rational.fromInt(180),
    aliases: const ['deg'],
  );
  static final turn = degree.scaled(
    id: 'turn',
    name: 'turn',
    multiple: Rational.fromInt(360),
  );
  static final arcminute = degree.scaled(
    id: 'arcmin',
    name: 'arcminute',
    multiple: Rational.fromInt(1, 60),
  );
  static final arcsecond = degree.scaled(
    id: 'arcsec',
    name: 'arcsecond',
    multiple: Rational.fromInt(1, 3600),
  );
  static final kelvin = AffineScale<Temperature>(
    interval: kelvinInterval,
    origin: kelvinInterval.zero,
    id: 'K',
    name: 'kelvin',
    plural: 'kelvins',
  );
  static final celsius = AffineScale<Temperature>(
    interval: celsiusInterval,
    origin: kelvinInterval(273.15),
    id: '°C',
    name: 'degree Celsius',
    plural: 'degrees Celsius',
    aliases: const ['degC', 'Celsius'],
  );
  static final fahrenheit = AffineScale<Temperature>(
    interval: fahrenheitInterval,
    origin: fahrenheitInterval(459.67),
    id: '°F',
    name: 'degree Fahrenheit',
    plural: 'degrees Fahrenheit',
    aliases: const ['degF', 'Fahrenheit'],
  );
  static final rankine = AffineScale<Temperature>(
    interval: rankineInterval,
    origin: kelvinInterval.zero,
    id: '°R',
    name: 'degree Rankine',
    plural: 'degrees Rankine',
    aliases: const ['degR', 'Rankine'],
  );

  static final squareCentimeter = _square(SiPrefix.centi);
  static final squareMillimeter = _square(SiPrefix.milli);
  static final squareKilometer = _square(SiPrefix.kilo);
  static final cubicCentimeter = _cube(SiPrefix.centi);
  static final cubicMillimeter = _cube(SiPrefix.milli);
  static final cubicKilometer = _cube(SiPrefix.kilo);

  static LinearUnit<Area> _square(SiPrefix prefix) => squareMeter.scaled(
    id: '${prefix.symbol}m²',
    name: 'square ${prefix.name}meter',
    multiple: prefix.factor.pow(2),
    aliases: ['${prefix.symbol}m2', '${prefix.symbol}m^2'],
  );
  static LinearUnit<Volume> _cube(SiPrefix prefix) => cubicMeter.scaled(
    id: '${prefix.symbol}m³',
    name: 'cubic ${prefix.name}meter',
    multiple: prefix.factor.pow(3),
    aliases: [
      '${prefix.symbol}m3',
      '${prefix.symbol}m^3',
      if (prefix == SiPrefix.centi) 'cc',
    ],
  );

  static Iterable<Unit<Dimension>> _standard() sync* {
    final named = <Unit<Dimension>>[
      gram,
      meter,
      second,
      ampere,
      mole,
      candela,
      radian,
      bit,
      hertz,
      newton,
      pascal,
      joule,
      watt,
      coulomb,
      volt,
      ohm,
      farad,
      siemens,
      weber,
      tesla,
      henry,
      katal,
      steradian,
      lumen,
      lux,
      liter,
      byte,
      electronVolt,
      wattHour,
      squareMeter,
      cubicMeter,
      meterPerSecond,
      meterPerSecondSquared,
      kilogramPerCubicMeter,
      cubicMeterPerSecond,
      bitPerSecond,
      joulePerKilogram,
      molePerCubicMeter,
      pascalSecond,
      squareMeterPerSecond,
      item,
      dozen,
      one,
      percent,
      perMille,
      partsPerMillion,
      tonne,
      carat,
      pound,
      ounce,
      stone,
      grain,
      troyOunce,
      shortTon,
      longTon,
      inch,
      foot,
      yard,
      mile,
      nauticalMile,
      angstrom,
      astronomicalUnit,
      minute,
      hour,
      day,
      week,
      hectare,
      acre,
      squareInch,
      squareFoot,
      squareYard,
      squareMile,
      cubicInch,
      cubicFoot,
      cubicYard,
      usGallon,
      usQuart,
      usPint,
      usCup,
      usFluidOunce,
      usTablespoon,
      usTeaspoon,
      imperialGallon,
      imperialQuart,
      imperialPint,
      imperialFluidOunce,
      metricCup,
      metricTablespoon,
      metricTeaspoon,
      australianTablespoon,
      labelCup,
      labelFluidOunce,
      kilometerPerHour,
      milePerHour,
      knot,
      standardGravity,
      gramPerMilliliter,
      gramPerLiter,
      milligramPerLiter,
      literPerSecond,
      literPerMinute,
      literPerHour,
      bar,
      standardAtmosphere,
      torr,
      calorie,
      kilocalorie,
      kilocaloriePerGram,
      kilojoulePerGram,
      molePerLiter,
      millimolePerLiter,
      poise,
      stokes,
      kelvinInterval,
      celsiusInterval,
      fahrenheitInterval,
      rankineInterval,
      kilogram,
      milligram,
      microgram,
      centigram,
      decigram,
      hectogram,
      nanogram,
      megagram,
      kilometer,
      centimeter,
      millimeter,
      micrometer,
      nanometer,
      milliliter,
      centiliter,
      deciliter,
      microliter,
      kiloliter,
      millisecond,
      microsecond,
      nanosecond,
      kilojoule,
      megajoule,
      kilowatt,
      megawatt,
      milliwatt,
      millivolt,
      milliampere,
      kilopascal,
      hectopascal,
      megapascal,
      millimole,
      gigabyte,
      megabyte,
      kilobyte,
      megabit,
      gigabit,
      kilohertz,
      megahertz,
      gigahertz,
      degree,
      turn,
      arcminute,
      arcsecond,
      celsius,
      kelvin,
      fahrenheit,
      rankine,
      kilowattHour,
      squareCentimeter,
      squareMillimeter,
      squareKilometer,
      cubicCentimeter,
      cubicMillimeter,
      cubicKilometer,
    ];
    yield* named;
    final used = named.map((unit) => unit.id).toSet();
    for (final prefix in SiPrefix.values) {
      for (final base in <LinearUnit<Dimension>>[
        gram,
        meter,
        second,
        ampere,
        mole,
        candela,
        radian,
        bit,
        hertz,
        newton,
        pascal,
        joule,
        watt,
        coulomb,
        volt,
        ohm,
        farad,
        siemens,
        weber,
        tesla,
        henry,
        katal,
        steradian,
        lumen,
        lux,
        liter,
        byte,
        electronVolt,
        wattHour,
        bitPerSecond,
      ]) {
        if (used.add('${prefix.symbol}${base.id}')) yield prefix.apply(base);
      }
      if (used.add('${prefix.symbol}m²')) yield _square(prefix);
      if (used.add('${prefix.symbol}m³')) yield _cube(prefix);
    }
    const binary = [
      'kibi',
      'mebi',
      'gibi',
      'tebi',
      'pebi',
      'exbi',
      'zebi',
      'yobi',
    ];
    for (final (index, name) in binary.indexed) {
      final symbol = '${name[0].toUpperCase()}i';
      final factor = Rational(BigInt.one << ((index + 1) * 10));
      yield bit.scaled(
        id: '${symbol}bit',
        name: '${name}bit',
        multiple: factor,
      );
      yield byte.scaled(
        id: '${symbol}B',
        name: '${name}byte',
        multiple: factor,
      );
    }
  }
}
