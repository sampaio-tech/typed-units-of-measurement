import '../src/locale_data.dart';
import '../src/cldr/cardinals.dart';
import '../src/cldr/common.dart';

final catalog = UnitLanguage('az', [
  UnitLocale(
    'az',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
  UnitLocale(
    'az-Arab',
    const LocaleDigits(1776, "٫", "٬", "\u200e-\u200e", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'az-Arab-IQ',
    const LocaleDigits(1776, "٫", "٬", "\u200e-\u200e", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'az-Arab-TR',
    const LocaleDigits(1776, "٫", "٬", "\u200e-\u200e", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'az-Cyrl',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    common2,
  ),
  UnitLocale(
    'az-Latn',
    const LocaleDigits(48, ",", ".", "-", 3, 3, 1),
    cardinal1,
    _table0,
  ),
]);
final _table0 = PatternTable(
  r'''{"%":["{0} faiz","{0}%","{0}%"],"A":["{0} amper","{0} A","{0} A"],"B":["{0} bayt","{0} bayt","{0} bayt"],"C":["{0} kulomb","{0} kulomb","{0} K"],"F":["{0} F","{0} F","{0} F"],"GB":["{0} giqabayt","{0} GB","{0} GB"],"GHz":["{0} giqahers","{0} GHz","{0} GHz"],"GW":["{0} giqavatt","{0} GW","{0} GVt"],"Gbit":["{0} giqabit","{0} Gb","{0} Gb"],"H":["{0} H","{0} H","{0} H"],"Hz":["{0} hers","{0} Hz","{0} Hz"],"J":["{0} coul","{0} c","{0} c"],"K":["{0} dərəcə Kelvin","{0} K","{0} K"],"L":["{0} litr","{0} l","{0} l"],"MB":["{0} meqabayt","{0} MB","{0} MB"],"MHz":["{0} meqahers","{0} MHz","{0} MHz"],"ML":["{0} meqalitr","{0} ML","{0} Ml"],"MPa":["{0} meqapaskal","{0} MPa","{0} MPa"],"MW":["{0} meqavatt","{0} MW","{0} MVt"],"Mbit":["{0} meqabit","{0} Mb","{0} Mb"],"N":["{0} nyuton","{0} N","{0} N"],"PB":["{0} petabayt","{0} PB","{0} PB"],"Pa":["{0} paskal","{0} Pa","{0} Pa"],"S":["{0} S","{0} S","{0} S"],"T":["{0} T","{0} T","{0} T"],"TB":["{0} terabayt","{0} TB","{0} TB"],"Tbit":["{0} terabit","{0} Tb","{0} Tb"],"V":["{0} volt","{0} V","{0} V"],"W":["{0} vatt","{0} W","{0} Vt"],"Wb":["{0} Wb","{0} Wb","{0} Wb"],"acre":["{0} akr","{0} ak","{0} ak"],"arcmin":["{0} dəqiqə","{0}dəq",{"one":"{0}′","other":"{0}dəq"}],"arcsec":["{0} saniyə","{0}san","{0}san"],"atm":["{0} atmosfer","{0} atm","{0} atm"],"au":["{0} astronomik vahid","{0} av","{0} av"],"bar":["{0} bar","{0} bar","{0} bar"],"bit":["{0} bit","{0} bit","{0} bit"],"cL":["{0} santilitr","{0} sL","{0} sl"],"cal":["{0} kalori","{0} kal","{0} kal"],"cd":["{0} kandela","{0} kd","{0} kd"],"cm":["{0} santimetr","{0} sm","{0} sm"],"cm²":["{0} kvadrat santimetr","{0} sm²","{0} sm²"],"cm³":["{0} kub santimetr","{0} sm³","{0} sm³"],"ct":["{0} karat","{0} CD","{0} CD"],"cup_metric":["{0} mc","{0} mc","{0} mf"],"cup_us":["{0} stəkan","{0} st","{0} st"],"d":["{0} gün","{0} gün","{0} gün"],"dL":["{0} desilitr","{0} dL","{0} dl"],"dm":["{0} dm","{0} dm","{0} dm"],"eV":["{0} elektronvolt","{0} eV","{0} eV"],"fl_oz_imp":["{0} fl oz İmp.","{0} fl oz İmp.","{0}fl oz Im"],"fl_oz_us":["{0} maye unsiyası","{0} fl oz","{0} fl oz"],"ft":["{0} fut","{0} ft","{0} ft"],"ft²":["{0} kvadrat fut","{0} kv ft","{0} ft²"],"ft³":["{0} kub fut","{0} ft³","{0} ft³"],"g":["{0} qram","{0} q","{0} q"],"g0":["{0} g qüvvəsi","{0} G","{0} G"],"gal_imp":["{0} imp. qallon","{0} imp. qal","{0} imp.qal"],"gal_us":["{0} qallon","{0} qal","{0} qal"],"gr":["{0} qranul","{0} qranul","{0} qranul"],"h":["{0} saat","{0} saat","{0} saat"],"hL":["{0} hektolitr","{0} hL","{0} hl"],"hPa":["{0} hektopaskal","{0} hPa","{0} hPa"],"ha":["{0} hektar","{0} ha","{0} ha"],"in":["{0} düym","{0} in","{0} in"],"in²":["{0} kvadrat düym","{0} in²","{0} in²"],"in³":["{0} kub düym","{0} in³","{0} in³"],"item":["{0} element","{0} element","{0} element"],"kB":["{0} kilobayt","{0} kB","{0} kB"],"kHz":["{0} kilohers","{0} kHz","{0} kHz"],"kJ":["{0} kilocoul","{0} kc","{0} kc"],"kPa":["{0} kilopaskal","{0} kPa","{0} kPa"],"kW":["{0} kilovatt","{0} kW","{0} kVt"],"kWh":["{0} kilovatt-saat","{0} kWh","{0} kVt/saat"],"kat":["{0} kat","{0} kat","{0} kat"],"kbit":["{0} kilobit","{0} kb","{0} kb"],"kcal":["{0} kilokalori","{0} kkal","{0} kkal"],"kg":["{0} kiloqram","{0} kq","{0} kq"],"km":["{0} kilometr","{0} km","{0} km"],"km/h":["{0} kilometr/saat","{0} km/saat","{0} km/saat"],"km²":["{0} kvadrat kilometr","{0} kv km","{0} km²"],"km³":["{0} kub kilometr","{0} km³","{0} km³"],"kn":["{0} kn","{0} kn","{0} kn"],"lb":["{0} funt","{0} lb","{0} lb"],"lm":["{0} lümen","{0} lm","{0} lm"],"lx":["{0} lüks","{0} lx","{0} lx"],"m":["{0} metr","{0} m","{0} m"],"m/s":["{0} metr/saniyə","{0} m/s","{0} m/s"],"m/s²":["{0} metr kvadrat saniyə","{0} m/s²","{0} m/s²"],"mA":["{0} milliamper","{0} mA","{0} mA"],"mL":["{0} millilitr","{0} mL","{0} ml"],"mW":["{0} millivatt","{0} mW","{0} mVt"],"mg":["{0} milliqram","{0} mq","{0} mq"],"mi":["{0} mil","{0} mil","{0} mil"],"min":["{0} dəqiqə","{0} dəq","{0} dəq"],"mi²":["{0} kvadrat mil","{0} kv mil","{0} mil²"],"mm":["{0} millimetr","{0} mm","{0} mm"],"mol":["{0} mol","{0} mol","{0} mol"],"mph":["{0} mil/saat","{0} mil/saat","{0} mil/saat"],"ms":["{0} millisaniyə","{0} msan","{0} msan"],"m²":["{0} kvadrat metr","{0} kv m","{0} m²"],"m³":["{0} kub metr","{0} m³","{0} m³"],"nm":["{0} nm","{0} nm","{0} nm"],"nmi":["{0} nmi","{0} nmi","{0} nmi"],"ns":["{0} nanosaniyə","{0} nsan","{0} nsan"],"oz":["{0} unsiya","{0} oz","{0} oz"],"oz_t":["{0} troy unsiyası","{0} oz t","{0} oz t"],"pm":["{0} pikometr","{0} pm","{0} pm"],"ppm":["{0} milyonda hissəcik","{0} hs/mln","{0} hs/mln"],"pt_imp":["{0} pt Imp.","{0} pt Imp.","{0} pt Imp."],"pt_us":["{0} pint","{0} pt","{0} pt"],"qt_imp":["{0} İmp. kvarta","{0} kvarta İmp.","{0}qt-Imp."],"qt_us":["{0} kvart","{0} qt","{0} qt"],"rad":["{0} radian","{0} rad","{0} rad"],"s":["{0} saniyə","{0} san","{0} san"],"sr":["{0} sr","{0} sr","{0} sr"],"st":["{0} stone","{0} stone","{0} stoun"],"t":["{0} metrik ton","{0} t","{0} t"],"tbsp_us":["{0} xörək qaşığı","{0} xrqş","{0} xrqş"],"ton_us":["{0} ton","{0} tn","{0} tn"],"tsp_us":["{0} çay qaşığı","{0} çyqş","{0} çyqş"],"turn":["{0} dövrə","{0} döv","{0} döv"],"wk":["{0} həftə","{0} hft","{0} hft"],"yd":["{0} yard","{0} yd","{0} yd"],"yd²":["{0} yd²","{0} yd²","{0} yd²"],"yd³":["{0} kub yard","{0} yd³","{0} yd³"],"°":["{0} dərəcə","{0} dər","{0} dər"],"°C":["{0} dərəcə Selsi","{0}°C","{0}°"],"°F":["{0} dərəcə Farengeyt","{0}°F","{0}°F"],"°R":["{0} °R","{0} °R","{0} °R"],"µg":["{0} mikroqram","{0} μq","{0} μq"],"µm":["{0} μm","{0} μm","{0} μm"],"µs":["{0} mikrosaniyə","{0} μsan","{0} μsan"],"Ω":["{0} om","{0} Ω","{0} Ω"],"‰":["{0} promil","{0}‰","{0}‰"]}''',
);
