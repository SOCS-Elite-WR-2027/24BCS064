import '../../models/buying_recommendation.dart';
import '../../models/inspection_record.dart';
import 'buying_recommendation_engine.dart';
import 'health_score_engine.dart';
import 'odometer_analyzer.dart';
import 'repair_cost_estimator.dart';

class InspectionAssistantEngine {
  const InspectionAssistantEngine();

  String respond(
    String question, {
    InspectionRecord? activeInspection,
  }) {
    final q = question.trim().toLowerCase();

    if (q.contains('worth buying') || q.contains('should i buy') || q.contains('recommend')) {
      if (activeInspection == null) {
        return 'Start an inspection first so I can evaluate its health score, missing checks, and critical issues. Never buy a used vehicle with unresolved safety, engine, flood, or document red flags.';
      }
      final score = const HealthScoreEngine().calculateForRecord(activeInspection);
      final estimate = const RepairCostEstimator().estimateForRecord(activeInspection);
      final rec = const BuyingRecommendationEngine().evaluate(
        score,
        estimate: estimate,
        askingPrice: activeInspection.vehicle?.askingPrice,
      );
      final verdictText = switch (rec.verdict) {
        RecommendationVerdict.recommended => 'Recommended',
        RecommendationVerdict.buyOnlyAfterRepairs => 'Buy Only After Repairs',
        RecommendationVerdict.avoidBuying => 'Avoid Buying',
      };
      return 'For ${activeInspection.vehicleLabel}: current verdict is "$verdictText" '
          '(score ${score.overallScore}/100, ${score.missingItemCount} incomplete checks, '
          '${score.criticalIssues.length} critical flags). '
          'Estimated repairs: INR ${estimate.minCost.round()} - ${estimate.maxCost.round()} (indicative). '
          '${rec.reasons.join(" ")}';
    }

    if (q.contains('accident')) {
      return 'Look for mismatched paint shades, overspray on rubber seals, uneven panel gaps, '
          'welding marks or fresh sealant around apron/pillars/boot floor, replaced headlamps of different ages, '
          'and non-uniform bolt paint on bonnet/doors. Always confirm suspected structural damage on a workshop lift.';
    }

    if (q.contains('engine')) {
      return 'Inspect during a cold start: check engine oil (milky sludge suggests coolant mixing), '
          'coolant reservoir level/colour, oil leaks underneath, belt cracks, rough idling, ticking/knocking sounds, '
          'excessive blue/white/black exhaust smoke, and dashboard warning lights (Check Engine should turn off after starting).';
    }

    if (q.contains('overpriced') || q.contains('price')) {
      if (activeInspection?.vehicle != null) {
        final estimate = const RepairCostEstimator().estimateForRecord(activeInspection!);
        final price = activeInspection.vehicle!.askingPrice.round();
        return 'Asking price recorded: INR $price. Indicative repair buffer from logged issues is '
            'INR ${estimate.minCost.round()} - ${estimate.maxCost.round()}. '
            'Compare similar model-year listings in your city and deduct pending tyres, insurance renewal, and workshop repairs. '
            'Offline mode does not fetch live market pricing.';
      }
      return 'Compare 3-5 identical year/variant/odometer listings in your city, deduct upcoming tyre/service/insurance expenses, '
          'and verify if service records justify the asking price. Live market price data is unavailable in offline mode.';
    }

    if (q.contains('odometer') || q.contains('mileage') || q.contains('tamper')) {
      if (activeInspection != null) {
        final odo = const OdometerAnalyzer().analyze(
          activeInspection.odometerEntries,
          manufacturingYear: activeInspection.vehicle?.year,
        );
        return odo.hasPotentialInconsistency
            ? 'Flagged patterns: ${odo.warnings.join(" ")} ${odo.cautionNote}'
            : 'No discrepancies were found in ${activeInspection.odometerEntries.length} recorded reading(s). ${odo.cautionNote}';
      }
      return 'Cross-check dashboard km against chronological service invoices, PUC slips, tyre wear, and pedal/steering wear. '
          'Discrepancies are warning signs only, not definitive proof without documentary evidence.';
    }

    if (q.contains('inspect before') || q.contains('checklist') || q.contains('what should')) {
      return 'Prioritise: (1) matching RC, VIN, engine number & insurance, (2) cold-start engine & exhaust smoke, '
          '(3) accident/flood signs (panel gaps, rust under seats, damp carpets, connector corrosion), '
          '(4) brakes, steering, suspension & clutch on a test drive, and (5) tyre tread depth/age plus odometer history.';
    }

    return 'You can ask me: "Is this vehicle worth buying?", "What are the signs of an accident?", '
        '"How can I identify engine problems?", "What should I inspect before buying?", or "Is this vehicle overpriced?". '
        'Note: This assistant runs offline using deterministic inspection guidance (no cloud LLM connected).';
  }
}
