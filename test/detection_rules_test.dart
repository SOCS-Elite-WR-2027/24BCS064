import 'package:automobile/models/odometer_entry.dart';
import 'package:automobile/models/tyre_measurement.dart';
import 'package:automobile/services/engines/odometer_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OdometerAnalyzer flags decrease and low annual mileage cautiously', () {
    const analyzer = OdometerAnalyzer();
    final result = analyzer.analyze(
      [
        OdometerEntry(
          id: '1',
          recordedDate: DateTime(2024, 1, 1),
          odometerKm: 50000,
          source: OdometerSource.serviceRecord,
        ),
        OdometerEntry(
          id: '2',
          recordedDate: DateTime(2025, 1, 1),
          odometerKm: 42000,
          source: OdometerSource.dashboard,
        ),
      ],
      manufacturingYear: 2015,
    );

    expect(result.hasPotentialInconsistency, isTrue);
    expect(result.warnings.first, contains('decreased'));
    expect(result.cautionNote, contains('do not constitute proof'));
  });

  test('TyreMeasurement recommends replacement for low tread, cracks, and age', () {
    const tyre = TyreMeasurement(
      position: TyrePosition.frontLeft,
      treadMm: 1.2,
      pressurePsi: 24,
      dotCode: '1218',
      unevenWear: true,
      cracks: true,
    );

    final recs = tyre.recommendations(currentYear: 2026);
    expect(recs.any((r) => r.contains('1.6 mm')), isTrue);
    expect(recs.any((r) => r.contains('Low pressure')), isTrue);
    expect(recs.any((r) => r.contains('Uneven wear')), isTrue);
    expect(recs.any((r) => r.contains('cracks')), isTrue);
    expect(recs.any((r) => r.contains('years old')), isTrue);
  });
}
