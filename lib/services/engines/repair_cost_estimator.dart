import '../../core/constants/app_constants.dart';
import '../../models/checklist_item.dart';
import '../../models/damage_observation.dart';
import '../../models/inspection_record.dart';
import '../../models/repair_estimate.dart';
import '../../models/tyre_measurement.dart';

class RepairCostEstimator {
  const RepairCostEstimator();

  RepairEstimate estimate(
    List<ChecklistItem> items, {
    String brand = '',
    String locationTier = 'Metro',
  }) {
    return estimateForRecord(
      InspectionRecord(
        id: 'adhoc',
        userId: 'adhoc',
        vehicleId: 'adhoc',
        vehicleLabel: brand,
        status: InspectionStatus.draft,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        checklistItems: items,
      ),
      locationTier: locationTier,
    );
  }

  RepairEstimate estimateForRecord(
    InspectionRecord record, {
    String locationTier = 'Metro',
  }) {
    final locationFactor = switch (locationTier) {
      'Metro' => 1.15,
      'Tier 2' => 1.0,
      _ => 0.9,
    };

    final brandLower = (record.vehicle?.brand ?? record.vehicleLabel).toLowerCase();
    final isPremium = brandLower.contains('bmw') ||
        brandLower.contains('audi') ||
        brandLower.contains('mercedes') ||
        brandLower.contains('volvo') ||
        brandLower.contains('jaguar');
    final brandFactor = isPremium ? 2.4 : 1.0;
    final multiplier = locationFactor * brandFactor;

    var minTotal = 0.0;
    var maxTotal = 0.0;
    final breakdown = <String, String>{};

    void addLine(String label, double baseMin, double baseMax) {
      final lo = (baseMin * multiplier).roundToDouble();
      final hi = (baseMax * multiplier).roundToDouble();
      minTotal += lo;
      maxTotal += hi;
      breakdown[label] = 'INR ${lo.round()} - ${hi.round()}';
    }

    for (final item in record.checklistItems) {
      if (item.rating == ItemRating.good || item.rating == ItemRating.uninspected) {
        continue;
      }
      final isDamaged = item.rating == ItemRating.damaged;
      final (lo, hi) = switch (item.category) {
        InspectionCategory.engine => isDamaged ? (12000.0, 45000.0) : (2500.0, 8500.0),
        InspectionCategory.mechanical => isDamaged ? (8000.0, 30000.0) : (2000.0, 7500.0),
        InspectionCategory.flood => isDamaged ? (15000.0, 50000.0) : (3500.0, 12000.0),
        InspectionCategory.exterior => isDamaged ? (4500.0, 18000.0) : (1500.0, 5000.0),
        InspectionCategory.interior => isDamaged ? (4000.0, 15000.0) : (1200.0, 4500.0),
      };
      addLine(item.label, lo, hi);
    }

    for (final tyre in record.tyres) {
      if (!tyre.isInspected) continue;
      final recs = tyre.recommendations();
      if (recs.any((r) => r.contains('Critical') || r.contains('cracks'))) {
        addLine('${tyre.position.displayName} replacement', 3500, 9000);
      }
    }

    for (final obs in record.damageObservations.where(
      (o) => o.source == ObservationSource.confirmedInspection,
    )) {
      if (obs.severity.toLowerCase() == 'severe') {
        addLine('Structural/accident: ${obs.label}', 20000, 75000);
      } else if (obs.severity.toLowerCase() == 'moderate') {
        addLine('Accident repair: ${obs.label}', 8000, 25000);
      }
    }

    return RepairEstimate(
      minCost: minTotal,
      maxCost: maxTotal,
      breakdown: breakdown,
      disclaimer: AppConstants.repairCostDisclaimer,
    );
  }
}
