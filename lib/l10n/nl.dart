import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';

final catalog = UnitLanguage('nl', [
  UnitLocale(
    'nl',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-AW',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-BE',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-BQ',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-CW',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-SR',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
  UnitLocale(
    'nl-SX',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal5,
    _table0,
  ),
]);
final _table0 = PatternTable(
  r'''{"%":["{0} procent","{0}%","{0}%"],"A":["{0} ampère","{0} A","{0} A"],"B":["{0} byte","{0} byte","{0} byte"],"C":["{0} coulomb","{0} C","{0} C"],"F":["{0} farad","{0} F","{0} F"],"GB":["{0} gigabyte","{0} GB","{0} GB"],"GHz":["{0} gigahertz","{0} GHz","{0} GHz"],"GW":["{0} gigawatt","{0} GW","{0} GW"],"Gbit":[{"one":"{0} gigabit","other":"{0} gigabits"},"{0} Gb","{0} Gb"],"H":[{"one":"{0} henry","other":"{0} henry's"},"{0} H","{0} H"],"Hz":["{0} hertz","{0} Hz","{0} Hz"],"J":[{"one":"{0} joule","other":"{0} joules"},"{0} J","{0} J"],"K":["{0} kelvin","{0} K","{0} K"],"L":["{0} liter","{0} l","{0} l"],"MB":["{0} megabyte","{0} MB","{0} MB"],"MHz":["{0} megahertz","{0} MHz","{0} MHz"],"ML":["{0} megaliter","{0} ML","{0} ML"],"MPa":["{0} megapascal","{0} MPa","{0} MPa"],"MW":["{0} megawatt","{0} MW","{0} MW"],"Mbit":[{"one":"{0} megabit","other":"{0} megabits"},"{0} Mb","{0} Mb"],"N":["{0} newton","{0} N","{0} N"],"PB":["{0} petabyte","{0} PB","{0} PB"],"Pa":["{0} pascal","{0} Pa","{0} Pa"],"S":["{0} siemens","{0} S","{0} S"],"T":["{0} tesla","{0} T","{0} T"],"TB":["{0} terabyte","{0} TB","{0} TB"],"Tbit":[{"one":"{0} terabit","other":"{0} terabits"},"{0} Tb","{0} Tb"],"V":["{0} volt","{0} V","{0} V"],"W":["{0} watt","{0} W","{0} W"],"Wb":["{0} weber","{0} Wb","{0} Wb"],"acre":[{"one":"{0} acre","other":"{0} acres"},{"one":"{0} acre","other":"{0} acres"},{"one":"{0} acre","other":"{0} acres"}],"arcmin":[{"one":"{0} boogminuut","other":"{0} boogminuten"},"{0}′","{0}′"],"arcsec":[{"one":"{0} boogseconde","other":"{0} boogseconden"},"{0}″","{0}″"],"atm":["{0} atmosfeer","{0} atm","{0} atm"],"au":[{"one":"{0} astronomische eenheid","other":"{0} astronomische eenheden"},"{0} AE","{0} AE"],"bar":["{0} bar","{0} bar","{0} bar"],"bit":[{"one":"{0} bit","other":"{0} bits"},{"one":"{0} bit","other":"{0} bits"},{"one":"{0} bit","other":"{0} bits"}],"cL":["{0} centiliter","{0} cl","{0} cl"],"cal":[{"one":"{0} calorie","other":"{0} calorieën"},"{0} cal","{0} cal"],"cd":["{0} candela","{0} cd","{0} cd"],"cm":["{0} centimeter","{0} cm","{0} cm"],"cm²":["{0} vierkante centimeter","{0} cm²","{0} cm²"],"cm³":["{0} kubieke centimeter","{0} cm³","{0} cm³"],"ct":["{0} karaat","{0} CD","{0} CD"],"cup_metric":["{0} metrische cup","{0} mc","{0}mc"],"cup_us":["{0} cup","{0} cup","{0} c"],"d":[{"one":"{0} dag","other":"{0} dagen"},{"one":"{0} dag","other":"{0} dagen"},"{0} d"],"dL":["{0} deciliter","{0} dl","{0} dl"],"dm":["{0} decimeter","{0} dm","{0} dm"],"eV":["{0} elektronvolt","{0} eV","{0} eV"],"fl_oz_imp":["{0} Imp. fluid ounce","{0} fl oz Imp.","{0} fl ozIm"],"fl_oz_us":["{0} fluid ounce","{0} fl oz","{0} fl oz"],"ft":["{0} voet","{0} ft","{0} ft"],"ft²":["{0} vierkante voet","{0} ft²","{0} ft²"],"ft³":["{0} kubieke voet","{0} ft³","{0} ft³"],"g":["{0} gram","{0} g","{0} g"],"g0":[{"one":"{0} G-kracht","other":"{0} G-krachten"},"{0} G","{0} G"],"gal_imp":["{0} imp. gallon","{0} imp. gal","{0}galIm"],"gal_us":["{0} gallon","{0} gal","{0} gal"],"gr":["{0} grein","{0} grein","{0} gr"],"h":["{0} uur","{0} uur","{0} u"],"hL":["{0} hectoliter","{0} hl","{0} hl"],"hPa":["{0} hectopascal","{0} hPa","{0} hPa"],"ha":["{0} hectare","{0} ha","{0} ha"],"in":[{"one":"{0} inch","other":"{0} inches"},"{0} in","{0}″"],"in²":["{0} vierkante inch","{0} in²","{0} in²"],"in³":["{0} kubieke inch","{0} in³","{0} in³"],"item":[{"one":"{0} onderdeel","other":"{0} onderdelen"},"{0} ond.","{0} ond."],"kB":["{0} kilobyte","{0} kB","{0} kB"],"kHz":["{0} kilohertz","{0} kHz","{0} kHz"],"kJ":[{"one":"{0} kilojoule","other":"{0} kilojoules"},"{0} kJ","{0} kJ"],"kPa":["{0} kilopascal","{0} kPa","{0} kPa"],"kW":["{0} kilowatt","{0} kW","{0} kW"],"kWh":["{0} kilowattuur","{0} kWh","{0} kWh"],"kat":[{"one":"{0} katal","other":"{0} katals"},"{0} kat","{0} kat"],"kbit":[{"one":"{0} kilobit","other":"{0} kilobits"},"{0} kb","{0} kb"],"kcal":[{"one":"{0} kilocalorie","other":"{0} kilocalorieën"},"{0} kcal","{0} kcal"],"kg":["{0} kilogram","{0} kg","{0} kg"],"km":["{0} kilometer","{0} km","{0} km"],"km/h":["{0} kilometer per uur","{0} km/u","{0} km/u"],"km²":["{0} vierkante kilometer","{0} km²","{0} km²"],"km³":["{0} kubieke kilometer","{0} km³","{0} km³"],"kn":[{"one":"{0} knoop","other":"{0} knopen"},"{0} kt","{0} kt"],"lb":["{0} pound","{0} lb","{0} lb"],"lm":["{0} lumen","{0} lm","{0} lm"],"lx":["{0} lux","{0} lx","{0} lx"],"m":["{0} meter","{0} m","{0} m"],"m/s":["{0} meter per seconde","{0} m/s","{0} m/s"],"m/s²":["{0} meter per seconde kwadraat","{0} m/s²","{0} m/s²"],"mA":["{0} milliampère","{0} mA","{0} mA"],"mL":["{0} milliliter","{0} ml","{0} ml"],"mW":["{0} milliwatt","{0} mW","{0} mW"],"mg":["{0} milligram","{0} mg","{0} mg"],"mi":["{0} mijl","{0} mi","{0} mi"],"min":[{"one":"{0} minuut","other":"{0} minuten"},"{0} min","{0} m"],"mi²":["{0} vierkante mijl","{0} mi²","{0} mi²"],"mm":["{0} millimeter","{0} mm","{0} mm"],"mol":["{0} mol","{0} mol","{0} mol"],"mph":["{0} mijl per uur","{0} mi/h","{0} mi/h"],"ms":[{"one":"{0} milliseconde","other":"{0} milliseconden"},"{0} ms","{0} ms"],"m²":["{0} vierkante meter","{0} m²","{0} m²"],"m³":["{0} kubieke meter","{0} m³","{0} m³"],"nm":["{0} nanometer","{0} nm","{0} nm"],"nmi":[{"one":"{0} zeemijl","other":"{0} zeemijlen"},"{0} nmi","{0} nmi"],"ns":[{"one":"{0} nanoseconde","other":"{0} nanoseconden"},"{0} ns","{0} ns"],"oz":["{0} ounce","{0} oz","{0} oz"],"oz_t":["{0} troy ounce","{0} oz t","{0} oz t"],"pm":["{0} picometer","{0} pm","{0} pm"],"ppm":[{"one":"{0} part per million","other":"{0} parts per million"},"{0} ppm","{0} ppm"],"pt_imp":["{0} pt Imp.","{0} pt Imp.","{0} pt Imp."],"pt_us":["{0} pint","{0} pt","{0} pt"],"qt_imp":[{"one":"{0} imp. quart","other":"{0} imp. quarts"},"{0} imp. qt","{0} imp. qt"],"qt_us":["{0} quart","{0} qt","{0} qt"],"rad":[{"one":"{0} radiaal","other":"{0} radialen"},"{0} rad","{0} rad"],"s":[{"one":"{0} seconde","other":"{0} seconden"},"{0} sec","{0} s"],"sr":[{"one":"{0} ste­ra­diaal","other":"{0} ste­ra­dialen"},"{0} sr","{0} sr"],"st":["{0} stone","{0} st","{0} st"],"t":["{0} metrische ton","{0} t","{0} t"],"tbsp_us":[{"one":"{0} eetlepel","other":"{0} eetlepels"},"{0} el","{0} el"],"ton_us":["{0} ton","{0} ton","{0} ton"],"tsp_us":[{"one":"{0} theelepel","other":"{0} theelepels"},"{0} tl","{0} tl"],"turn":[{"one":"{0} toer","other":"{0} toeren"},"{0} tr","{0} t"],"wk":[{"one":"{0} week","other":"{0} weken"},{"one":"{0} wk","other":"{0} wkn"},"{0} w"],"yd":[{"one":"{0} yard","other":"{0} yards"},"{0} yd","{0} yd"],"yd²":["{0} vierkante yard","{0} yd²","{0} yd²"],"yd³":["{0} kubieke yard","{0} yd³","{0} yd³"],"°":[{"one":"{0} booggraad","other":"{0} booggraden"},"{0}°","{0}°"],"°C":[{"one":"{0} graad Celsius","other":"{0} graden Celsius"},"{0}°C","{0}°"],"°F":[{"one":"{0} graad Fahrenheit","other":"{0} graden Fahrenheit"},"{0}°F","{0}°F"],"°R":["{0} °R","{0} °R","{0} °R"],"µg":["{0} microgram","{0} μg","{0} μg"],"µm":["{0} micrometer","{0} μm","{0} μm"],"µs":[{"one":"{0} microseconde","other":"{0} microseconden"},"{0} μs","{0} μs"],"Ω":["{0} ohm","{0} Ω","{0} Ω"],"‰":["{0} promille","{0}‰","{0}‰"]}''',
);
