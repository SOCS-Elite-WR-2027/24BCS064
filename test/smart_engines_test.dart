import 'package:automobile/models/buying_recommendation.dart';
import 'package:automobile/models/checklist_item.dart';
import 'package:automobile/models/damage_observation.dart';
import 'package:automobile/models/document_record.dart';
import 'package:automobile/models/health_score.dart';
import 'package:automobile/models/inspection_record.dart';
import 'package:automobile/models/tyre_measurement.dart';
import 'package:automobile/services/engines/buying_recommendation_engine.dart';
import 'package:automobile/services/engines/health_score_engine.dart';
import 'package:automobile/services/engines/inspection_assistant_engine.dart';
import 'package:automobile/services/engines/repair_cost_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HealthScoreEngine never treats uninspected items as passed', () {
    const engine = HealthScoreEngine();
    final score = engine.calculate(const [
      ChecklistItem(
        id: '1',
        category: InspectionCategory.engine,
        label: 'Oil',
        rating: ItemRating.uninspected,
        isCritical: true,
      ),
      ChecklistItem(
        id: '2',
        category: InspectionCategory.exterior,
        label: 'Paint',
        rating: ItemRating.uninspected,
      ),
    ]);

    expect(score.overallScore, 0);
    expect(score.missingItemCount, 2);
    expect(score.riskLevel, RiskLevel.critical);
  });

  test('Severe confirmed accident triggers Avoid Buying verdict', () {
    final record = InspectionRecord(
      id: 'i1',
      userId: 'u1',
      vehicleId: 'v1',
      vehicleLabel: '2020 Demo Car',
      status: InspectionStatus.draft,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      checklistItems: const [
        ChecklistItem(
          id: '1',
          category: InspectionCategory.engine,
          label: 'Engine oil',
          rating: ItemRating.good,
          isCritical: true,
        ),
      ],
      documents: const [
        DocumentRecord(
          id: 'd1',
          type: DocumentType.rc,
          officialStatus: VerificationStatus.manualChecked,
        ),
      ],
      tyres: const [
        TyreMeasurement(
          position: TyrePosition.frontLeft,
          treadMm: 5.0,
          pressurePsi: 32,
          dotCode: '1225',
        ),
      ],
      damageObservations: const [
        DamageObservation(
          id: 'o1',
          source: ObservationSource.confirmedInspection,
          label: 'Front apron welding damage',
          severity: 'Severe',
        ),
      ],
    );

    final score = const HealthScoreEngine().calculateForRecord(record);
    final estimate = const RepairCostEstimator().estimateForRecord(record);
    final rec = const BuyingRecommendationEngine().evaluate(score, estimate: estimate);

    expect(rec.verdict, RecommendationVerdict.avoidBuying);
    expect(estimate.maxCost, greaterThan(0));
  });

  test('InspectionAssistantEngine answers core buyer questions', () {
    const assistant = InspectionAssistantEngine();
    expect(assistant.respond('What are the signs of an accident?'), contains('panel gaps'));
    expect(assistant.respond('How can I identify engine problems?'), contains('cold start'));
  });
}
