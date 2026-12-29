import 'package:typed_units_of_measurement/l10n/ar.dart' as ar;
import 'package:typed_units_of_measurement/localization.dart';

import 'support.dart';

void main() {
  final selected = Stopwatch()..start();
  final locale = UnitLocalizations([ar.catalog]).lookup('ar_EG')!;
  selected.stop();
  final cold = Stopwatch()..start();
  final sample = locale.pattern('m', UnitWidth.long, Cardinal.few)!;
  cold.stop();
  print(
    'Arabic language selection ${selected.elapsedMicroseconds} µs, '
    'first table lookup ${cold.elapsedMicroseconds} µs, $sample',
  );
  final formatter = MeasurementFormatter.localized(locale);
  final values = [for (var i = 0; i < 110; i++) Units.meter(i)];
  const ids = ['g', 'kg', 'm', 'mL', 'L', '°C', 'cup_us', 'cup_label'];
  measure(
    'pattern (7 hits, 1 miss)',
    100000,
    (i) =>
        locale
            .pattern(ids[i % ids.length], UnitWidth.long, Cardinal.few)
            ?.length ??
        0,
  );
  measure(
    'ar_EG long meters',
    10000,
    (i) => formatter.format(values[i % values.length]).length,
  );
}
