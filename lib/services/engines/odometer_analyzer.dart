import '../../core/constants/app_constants.dart';
import '../../models/odometer_entry.dart';

class OdometerAnalysisResult {
  const OdometerAnalysisResult({
    required this.warnings,
    required this.hasPotentialInconsistency,
    required this.cautionNote,
  });

  final List<String> warnings;
  final bool hasPotentialInconsistency;
  final String cautionNote;
}

class OdometerAnalyzer {
  const OdometerAnalyzer();

  List<String> findInconsistencies(List<OdometerEntry> entries) =>
      analyze(entries).warnings;

  OdometerAnalysisResult analyze(
    List<OdometerEntry> entries, {
    int? manufacturingYear,
  }) {
    final sorted = [...entries]
      ..sort((a, b) => a.recordedDate.compareTo(b.recordedDate));
    final warnings = <String>[];

    for (var i = 1; i < sorted.length; i++) {
      final prev = sorted[i - 1];
      final curr = sorted[i];
      if (curr.odometerKm < prev.odometerKm) {
        warnings.add(
          'Possible discrepancy: reading decreased from ${prev.odometerKm} km to ${curr.odometerKm} km.',
        );
      } else {
        final days = curr.recordedDate.difference(prev.recordedDate).inDays;
        final kmDiff = curr.odometerKm - prev.odometerKm;
        if (days > 0 && days <= 365 && kmDiff > 60000) {
          warnings.add(
            'Large jump detected: +$kmDiff km recorded within $days days.',
          );
        }
      }
    }

    if (sorted.isNotEmpty && manufacturingYear != null) {
      final latest = sorted.last;
      final ageYears = latest.recordedDate.year - manufacturingYear;
      if (ageYears >= 5 && latest.odometerKm > 0) {
        final avgPerYear = latest.odometerKm / ageYears;
        if (avgPerYear < 1500) {
          warnings.add(
            'Unusually low average usage (~${avgPerYear.round()} km/year over $ageYears years). Ask for service invoices to corroborate.',
          );
        }
      }
    }

    return OdometerAnalysisResult(
      warnings: warnings,
      hasPotentialInconsistency: warnings.isNotEmpty,
      cautionNote: AppConstants.odometerCaution,
    );
  }
}
