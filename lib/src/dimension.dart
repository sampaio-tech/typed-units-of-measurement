part of '../typed_units_of_measurement.dart';

sealed class Dimension {
  const Dimension._(this.primaryId);
  final String primaryId;
  DimensionVector get vector;

  @override
  bool operator ==(Object other) =>
      other is Dimension &&
      other.runtimeType == runtimeType &&
      other.primaryId == primaryId;

  @override
  int get hashCode => Object.hash(runtimeType, primaryId);
}

final class CustomDimension<Tag extends Object> extends Dimension {
  CustomDimension(String primaryId) : super._(_identifier(primaryId));

  @override
  late final vector = DimensionVector._({this: 1});
}

final class Mass extends Dimension {
  const Mass() : super._('kg');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Mass(): 1});
}

final class Length extends Dimension {
  const Length() : super._('m');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Length(): 1});
}

final class Time extends Dimension {
  const Time() : super._('s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Time(): 1});
}

final class ElectricCurrent extends Dimension {
  const ElectricCurrent() : super._('A');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const ElectricCurrent(): 1});
}

final class Temperature extends Dimension {
  const Temperature() : super._('ΔK');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Temperature(): 1});
}

final class AmountOfSubstance extends Dimension {
  const AmountOfSubstance() : super._('mol');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const AmountOfSubstance(): 1});
}

final class LuminousIntensity extends Dimension {
  const LuminousIntensity() : super._('cd');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const LuminousIntensity(): 1});
}

final class Angle extends Dimension {
  const Angle() : super._('rad');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Angle(): 1});
}

final class Information extends Dimension {
  const Information() : super._('bit');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Information(): 1});
}

final class Count extends Dimension {
  const Count() : super._('item');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Count(): 1});
}

final class Unity extends Dimension {
  const Unity() : super._('one');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({});
}

final class Area extends Dimension {
  const Area() : super._('m²');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Length(): 2});
}

final class Volume extends Dimension {
  const Volume() : super._('m³');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Length(): 3});
}

final class Speed extends Dimension {
  const Speed() : super._('m/s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Length(): 1,
    const Time(): -1,
  });
}

final class Acceleration extends Dimension {
  const Acceleration() : super._('m/s²');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Length(): 1,
    const Time(): -2,
  });
}

final class Frequency extends Dimension {
  const Frequency() : super._('Hz');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const Time(): -1});
}

final class Density extends Dimension {
  const Density() : super._('kg/m³');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): -3,
  });
}

final class Force extends Dimension {
  const Force() : super._('N');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 1,
    const Time(): -2,
  });
}

final class Pressure extends Dimension {
  const Pressure() : super._('Pa');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): -1,
    const Time(): -2,
  });
}

final class Energy extends Dimension {
  const Energy() : super._('J');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -2,
  });
}

final class Power extends Dimension {
  const Power() : super._('W');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -3,
  });
}

final class FlowRate extends Dimension {
  const FlowRate() : super._('m³/s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Length(): 3,
    const Time(): -1,
  });
}

final class DataRate extends Dimension {
  const DataRate() : super._('bit/s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Information(): 1,
    const Time(): -1,
  });
}

final class Charge extends Dimension {
  const Charge() : super._('C');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const ElectricCurrent(): 1,
    const Time(): 1,
  });
}

final class Voltage extends Dimension {
  const Voltage() : super._('V');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -3,
    const ElectricCurrent(): -1,
  });
}

final class Resistance extends Dimension {
  const Resistance() : super._('Ω');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -3,
    const ElectricCurrent(): -2,
  });
}

final class Capacitance extends Dimension {
  const Capacitance() : super._('F');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): -1,
    const Length(): -2,
    const Time(): 4,
    const ElectricCurrent(): 2,
  });
}

final class Conductance extends Dimension {
  const Conductance() : super._('S');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): -1,
    const Length(): -2,
    const Time(): 3,
    const ElectricCurrent(): 2,
  });
}

final class MagneticFlux extends Dimension {
  const MagneticFlux() : super._('Wb');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -2,
    const ElectricCurrent(): -1,
  });
}

final class MagneticFluxDensity extends Dimension {
  const MagneticFluxDensity() : super._('T');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Time(): -2,
    const ElectricCurrent(): -1,
  });
}

final class Inductance extends Dimension {
  const Inductance() : super._('H');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): 2,
    const Time(): -2,
    const ElectricCurrent(): -2,
  });
}

final class CatalyticActivity extends Dimension {
  const CatalyticActivity() : super._('kat');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const AmountOfSubstance(): 1,
    const Time(): -1,
  });
}

final class EnergyPerMass extends Dimension {
  const EnergyPerMass() : super._('J/kg');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Length(): 2,
    const Time(): -2,
  });
}

final class MolarConcentration extends Dimension {
  const MolarConcentration() : super._('mol/m³');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const AmountOfSubstance(): 1,
    const Length(): -3,
  });
}

final class DynamicViscosity extends Dimension {
  const DynamicViscosity() : super._('Pa·s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Mass(): 1,
    const Length(): -1,
    const Time(): -1,
  });
}

final class KinematicViscosity extends Dimension {
  const KinematicViscosity() : super._('m²/s');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const Length(): 2,
    const Time(): -1,
  });
}

final class SolidAngle extends Dimension {
  const SolidAngle() : super._('sr');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({const SolidAngle(): 1});
}

final class LuminousFlux extends Dimension {
  const LuminousFlux() : super._('lm');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const LuminousIntensity(): 1,
    const SolidAngle(): 1,
  });
}

final class Illuminance extends Dimension {
  const Illuminance() : super._('lx');
  @override
  DimensionVector get vector => _vector;
  static final _vector = DimensionVector._({
    const LuminousIntensity(): 1,
    const SolidAngle(): 1,
    const Length(): -2,
  });
}
