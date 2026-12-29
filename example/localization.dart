import 'dart:convert';

import 'package:typed_units_of_measurement/l10n/ar.dart' as ar;
import 'package:typed_units_of_measurement/l10n/en.dart' as en;
import 'package:typed_units_of_measurement/l10n/pt.dart' as pt;
import 'package:typed_units_of_measurement/localization.dart';

void main() {
  final languages = UnitLocalizations([ar.catalog, en.catalog, pt.catalog]);
  final distance = Units.meter(2);
  for (final tag in ['en_US', 'pt_BR', 'ar', 'ar_EG', 'ar_SA']) {
    final formatter = MeasurementFormatter.localized(languages.lookup(tag));
    print('$tag  ${formatter.format(distance)}');
  }
  print(jsonEncode(distance));
}
