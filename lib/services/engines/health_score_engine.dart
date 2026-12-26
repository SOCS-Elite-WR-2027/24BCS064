import '../../models/checklist_item.dart';
import '../../models/damage_observation.dart';
import '../../models/document_record.dart';
import '../../models/health_score.dart';
import '../../models/inspection_record.dart';
import '../../models/tyre_measurement.dart';

class HealthScoreEngine {
  const HealthScoreEngine();

  /// Computes a 0-100 score; missing/uninspected items never count as passed.
  HealthScore calculate(List<ChecklistItem> items) {
    return calculateForRecord(
      InspectionRecord(
        id: 'adhoc',
        userId: 'adhoc',
        vehicleId: 'adhoc',
        vehicleLabel: 'Vehicle',
        status: InspectionStatus.draft,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        checklistItems: items,
      ),
    );
  }

  HealthScore calculateForRecord(InspectionRecord record) {
    final categoryScores = <String, int>{};
    final criticalIssues = <String>[];
    var missingCount = 0;

    int scoreChecklist(List<ChecklistItem> items) {
      if (items.isEmpty) return 0;
      var earned = 0.0;
      for (final item in items) {
        switch (item.rating) {
          case ItemRating.good:
            earned += 1.0;
          case ItemRating.needsAttention:
            earned += 0.55;
            if (item.isCritical) {
              criticalIssues.add('${item.label} needs attention');
            }
          case ItemRating.damaged:
            earned += 0.0;
            if (item.isCritical) {
              criticalIssues.add('${item.label} is damaged');
            }
          case ItemRating.uninspected:
            earned += 0.0;
            missingCount++;
        }
      }
      return ((earned / items.length) * 100).round().clamp(0, 100);
    }

    for (final cat in InspectionCategory.values) {
      final items = record.itemsForCategory(cat);
      if (items.isNotEmpty) {
        categoryScores[cat.displayName] = scoreChecklist(items);
      }
    }

    if (record.tyres.isNotEmpty) {
      var tyreEarned = 0.0;
      for (final tyre in record.tyres) {
        if (!tyre.isInspected) {
          missingCount++;
          continue;
        }
        final recs = tyre.recommendations();
        if (recs.any((r) => r.contains('Critical') || r.contains('cracks'))) {
          tyreEarned += 0.0;
          criticalIssues.add('${tyre.position.displayName} requires immediate attention');
        } else if (recs.any((r) => r.contains('Low') || r.contains('Uneven') || r.contains('years old'))) {
          tyreEarned += 0.6;
        } else {
          tyreEarned += 1.0;
        }
      }
      categoryScores['Tyres'] = ((tyreEarned / record.tyres.length) * 100).round();
    }

    if (record.documents.isNotEmpty) {
      var docEarned = 0.0;
      for (final doc in record.documents) {
        if (doc.officialStatus == VerificationStatus.manualChecked) {
          docEarned += 1.0;
        } else {
          missingCount++;
        }
      }
      categoryScores['Documents'] =
          ((docEarned / record.documents.length) * 100).round();
    }

    final hasAnyChecklistInspected = record.checklistItems
        .any((i) => i.rating != ItemRating.uninspected);
    final hasAnyTyreInspected = record.tyres.any((t) => t.isInspected);
    final hasAnyDocChecked = record.documents
        .any((d) => d.officialStatus == VerificationStatus.manualChecked);
    final hasAnyInspectionData = hasAnyChecklistInspected ||
        hasAnyTyreInspected ||
        hasAnyDocChecked ||
        record.damageObservations.isNotEmpty;

    final confirmedAccident = record.damageObservations
        .where((o) => o.source == ObservationSource.confirmedInspection)
        .toList();
    var accidentScore = hasAnyInspectionData ? 100 : 0;
    for (final finding in confirmedAccident) {
      switch (finding.severity.toLowerCase()) {
        case 'severe':
          accidentScore -= 45;
          criticalIssues.add('Severe confirmed accident finding: ${finding.label}');
        case 'moderate':
          accidentScore -= 25;
        default:
          accidentScore -= 10;
      }
    }
    categoryScores['Accident History'] = accidentScore.clamp(0, 100);

    const weights = <String, double>{
      'Exterior Inspection': 0.14,
      'Interior Inspection': 0.10,
      'Engine Inspection': 0.22,
      'Mechanical Inspection': 0.18,
      'Flood Damage Detection': 0.12,
      'Tyres': 0.08,
      'Documents': 0.08,
      'Accident History': 0.08,
    };

    var weightedSum = 0.0;
    var totalWeight = 0.0;
    for (final entry in categoryScores.entries) {
      final w = weights[entry.key] ?? 0.1;
      weightedSum += entry.value * w;
      totalWeight += w;
    }

    final overall =
        totalWeight == 0 ? 0 : (weightedSum / totalWeight).round().clamp(0, 100);

    final hasSevereAccident = confirmedAccident
        .any((o) => o.severity.toLowerCase() == 'severe');
    final RiskLevel risk;
    if (hasSevereAccident || criticalIssues.length >= 3 || overall < 40) {
      risk = RiskLevel.critical;
    } else if (criticalIssues.isNotEmpty || overall < 60) {
      risk = RiskLevel.high;
    } else if (missingCount > 0 || overall < 80) {
      risk = RiskLevel.moderate;
    } else {
      risk = RiskLevel.low;
    }

    return HealthScore(
      overallScore: overall,
      categoryScores: categoryScores,
      riskLevel: risk,
      missingItemCount: missingCount,
      criticalIssues: criticalIssues,
    );
  }
}
