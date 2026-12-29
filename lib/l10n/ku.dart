import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('ku', [
  UnitLocale(
    'ku',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
  UnitLocale(
    'ku-Arab',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'ku-Arab-IR',
    const LocaleDigits(48, ".", ",", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'ku-Latn',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
  UnitLocale(
    'ku-Latn-IQ',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
  UnitLocale(
    'ku-Latn-SY',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
  UnitLocale(
    'ku-TR',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
]);
final _table0 = PatternTable(
  r'''{"%":["ji sedî {0}","%{0}","%{0}"],"A":["{0} A","{0} A","{0} A"],"B":["{0} byte","{0} byte","{0} byte"],"C":["{0} C","{0} C","{0} C"],"F":["{0} F","{0} F","{0} F"],"GB":["{0} GB","{0} GB","{0} GB"],"GHz":["{0} GHz","{0} GHz","{0} GHz"],"GW":["{0} GW","{0} GW","{0} GW"],"Gbit":["{0} Gb","{0} Gb","{0} Gb"],"H":["{0} H","{0} H","{0} H"],"Hz":["{0} Hz","{0} Hz","{0} Hz"],"J":["{0} J","{0} J","{0} J"],"K":["{0} K","{0} K","{0} K"],"L":["{0} l","{0} l","{0} l"],"MB":["{0} MB","{0} MB","{0} MB"],"MHz":["{0} MHz","{0} MHz","{0} MHz"],"ML":["{0} ML","{0} ML","{0} ML"],"MPa":["{0} MPa","{0} MPa","{0} MPa"],"MW":["{0} MW","{0} MW","{0} MW"],"Mbit":["{0} Mb","{0} Mb","{0} Mb"],"N":["{0} N","{0} N","{0} N"],"PB":["{0} PB","{0} PB","{0} PB"],"Pa":["{0} Pa","{0} Pa","{0} Pa"],"S":["{0} S","{0} S","{0} S"],"T":["{0} T","{0} T","{0} T"],"TB":["{0} TB","{0} TB","{0} TB"],"Tbit":["{0} Tb","{0} Tb","{0} Tb"],"V":["{0} V","{0} V","{0} V"],"W":["{0} W","{0} W","{0} W"],"Wb":["{0} Wb","{0} Wb","{0} Wb"],"acre":["{0} akre","{0} ac","{0} ac"],"arcmin":[{"one":"{0} deqîqeya kevanî","other":"{0} deqîqeyên kevanî"},"{0}′","{0}′"],"arcsec":[{"one":"{0} sanîyeya kevanî","other":"{0} sanîyeyên kevanî"},"{0}″","{0}″"],"atm":["{0} atm","{0} atm","{0} atm"],"au":["{0} yekeya astronomîk","{0} au","{0} au"],"bar":["{0} bar","{0} bar","{0} bar"],"bit":["{0} bit","{0} bit","{0} bit"],"cL":["{0} cL","{0} cL","{0} cL"],"cal":["{0} cal","{0} cal","{0} cal"],"cd":["{0} cd","{0} cd","{0} cd"],"cm":["{0} cm","{0} cm","{0}cm"],"cm²":["{0} santîmetre kare","{0} cm²","{0} cm²"],"cm³":["{0} cm³","{0} cm³","{0} cm³"],"ct":["{0} CD","{0} CD","{0} CD"],"cup_metric":["{0} mc","{0} mc","{0} mc"],"cup_us":["{0} c","{0} c","{0} c"],"d":["{0} roj","{0} roj","{0}r"],"dL":["{0} dL","{0} dL","{0} dL"],"dm":["{0} decîmetre","{0} dm","{0}dm"],"eV":["{0} eV","{0} eV","{0} eV"],"fl_oz_imp":["{0} fl oz Imp.","{0} fl oz Imp.","{0} fl oz Imp."],"fl_oz_us":["{0} fl oz US","{0} fl oz US","{0} fl oz US"],"ft":["{0} fît","{0} ft","{0}′"],"ft²":["{0} fît kare","{0} ft²","{0} ft²"],"ft³":["{0} ft³","{0} ft³","{0} ft³"],"g":["{0} g","{0} g","{0} g"],"g0":["{0} G","{0} G","{0} G"],"gal_imp":["{0} gal Imp.","{0} gal Imp.","{0} gal Imp."],"gal_us":["{0} gal US","{0} gal US","{0} gal US"],"gr":["{0} grain","{0} grain","{0} grain"],"h":["{0} saet","{0} st","{0}st"],"hL":["{0} hL","{0} hL","{0} hL"],"hPa":["{0} hPa","{0} hPa","{0} hPa"],"ha":["{0} ha","{0} ha","{0} ha"],"in":["{0} înç","{0} in","{0}″"],"in²":["{0} înç kare","{0} in²","{0} in²"],"in³":["{0} in³","{0} in³","{0} in³"],"item":["{0} item","{0} item","{0} item"],"kB":["{0} kB","{0} kB","{0} kB"],"kHz":["{0} kHz","{0} kHz","{0} kHz"],"kJ":["{0} kJ","{0} kJ","{0} kJ"],"kPa":["{0} kPa","{0} kPa","{0} kPa"],"kW":["{0} kW","{0} kW","{0} kW"],"kWh":["{0} kWh","{0} kWh","{0} kWh"],"kat":["{0} kat","{0} kat","{0} kat"],"kbit":["{0} kb","{0} kb","{0} kb"],"kcal":["{0} kcal","{0} kcal","{0} kcal"],"kg":["{0} kg","{0} kg","{0} kg"],"km":["{0} kîlometre","{0} km","{0} km"],"km/h":["{0} km/st","{0} km/st","{0} km/st"],"km²":["{0} kîlometre kare","{0} km²","{0} km²"],"km³":["{0} km³","{0} km³","{0} km³"],"kn":["{0} kn","{0} kn","{0} kn"],"lb":["{0} lb","{0} lb","{0} lb"],"lm":["{0} lm","{0} lm","{0} lm"],"lx":["{0} lx","{0} lx","{0} lx"],"m":["{0} metre","{0} m","{0}m"],"m/s":["{0} m/s","{0} m/s","{0} m/s"],"m/s²":["{0} m/s²","{0} m/s²","{0} m/s²"],"mA":["{0} mA","{0} mA","{0} mA"],"mL":["{0} mL","{0} mL","{0} mL"],"mW":["{0} mW","{0} mW","{0} mW"],"mg":["{0} mg","{0} mg","{0} mg"],"mi":["{0} mîl","{0} mi","{0}mi"],"min":["{0} deqîqe","{0} d","{0}d"],"mi²":["{0} mîl kare","{0} mi²","{0} mi²"],"mm":["{0} mîlîmetre","{0} mm","{0}mm"],"mol":["{0} mol","{0} mol","{0} mol"],"mph":["{0} mi/h","{0} mi/h","{0} mi/h"],"ms":["{0} ms","{0} ms","{0} ms"],"m²":["{0} metre kare","{0} m²","{0} m²"],"m³":["{0} m³","{0} m³","{0} m³"],"nm":["{0} nanometre","{0} nm","{0}nm"],"nmi":["{0} mîla behrê","{0} nmi","{0} nmi"],"ns":["{0} ns","{0} ns","{0} ns"],"oz":["{0} oz","{0} oz","{0} oz"],"oz_t":["{0} oz t","{0} oz t","{0} oz t"],"pm":["{0} pîkometre","{0} pm","{0}pm"],"ppm":["{0} ppm","{0} ppm","{0} ppm"],"pt_imp":["{0} pt Imp.","{0} pt Imp.","{0} pt Imp."],"pt_us":["{0} pt","{0} pt","{0} pt"],"qt_imp":["{0} qt Imp.","{0} qt Imp.","{0} qt Imp."],"qt_us":["{0} qt","{0} qt","{0} qt"],"rad":["{0} radyan","{0} rad","{0} rad"],"s":[{"one":"{0} sanîye","other":"{0} saniye"},"{0} sn","{0}sn"],"sr":["{0} sr","{0} sr","{0} sr"],"st":["{0} st","{0} st","{0} st"],"t":["{0} t","{0} t","{0} t"],"tbsp_us":["{0} tbsp","{0} tbsp","{0} tbsp"],"ton_us":["{0} tn","{0} tn","{0} tn"],"tsp_us":["{0} tsp","{0} tsp","{0} tsp"],"turn":["{0} dewr","{0} dwr","{0} dwr"],"wk":["{0} hefte","{0} hf","{0}hf"],"yd":["{0} yd","{0} yd","{0} yd"],"yd²":["{0} yarda kare","{0} yd²","{0} yd²"],"yd³":["{0} yd³","{0} yd³","{0} yd³"],"°":["{0} derece","{0}°","{0}°"],"°C":["{0}°C","{0}°C","{0}°C"],"°F":["{0}°F","{0}°F","{0}°F"],"°R":["{0} °R","{0} °R","{0} °R"],"µg":["{0} μg","{0} μg","{0} μg"],"µm":["{0} mîkrometre","{0} μm","{0}μm"],"µs":["{0} μs","{0} μs","{0} μs"],"Ω":["{0} Ω","{0} Ω","{0} Ω"],"‰":["{0}‰","{0}‰","{0}‰"]}''',
);
