import '../../models/buying_recommendation.dart';
import '../../models/health_score.dart';
import '../../models/repair_estimate.dart';

class BuyingRecommendationEngine {
  const BuyingRecommendationEngine();

  BuyingRecommendation evaluate(
    HealthScore score, {
    RepairEstimate? estimate,
    double? askingPrice,
  }) {
    final blockers = [...score.criticalIssues];
    final reasons = <String>[];

    if (score.riskLevel == RiskLevel.critical || blockers.length >= 3) {
      reasons.add('Multiple safety-critical or severe inspection defects detected.');
      if (estimate != null && estimate.maxCost > 0) {
        reasons.add(
          'Estimated repair ceiling is INR ${estimate.maxCost.round()} (indicative).',
        );
      }
      return BuyingRecommendation(
        verdict: RecommendationVerdict.avoidBuying,
        reasons: reasons,
        safetyBlockers: blockers,
      );
    }

    final highRepairRatio = estimate != null &&
        askingPrice != null &&
        askingPrice > 0 &&
        (estimate.maxCost / askingPrice) >= 0.2;

    if (score.missingItemCount > 0) {
      reasons.add(
        '${score.missingItemCount} inspection/document check(s) remain incomplete and were not counted as passed.',
      );
    }
    if (blockers.isNotEmpty) {
      reasons.add('Resolve flagged critical/safety items before completing purchase.');
    }
    if (highRepairRatio) {
      reasons.add(
        'Estimated repairs may exceed 20% of the asking price; negotiate or walk away.',
      );
    }

    if (reasons.isNotEmpty || score.overallScore < 80) {
      if (reasons.isEmpty) {
        reasons.add('Overall health score (${score.overallScore}/100) indicates minor to moderate work.');
      }
      return BuyingRecommendation(
        verdict: RecommendationVerdict.buyOnlyAfterRepairs,
        reasons: reasons,
        safetyBlockers: blockers,
      );
    }

    return BuyingRecommendation(
      verdict: RecommendationVerdict.recommended,
      reasons: [
        'All tracked checks are complete with a strong score (${score.overallScore}/100).',
        'Verify official registry records directly before paying.',
      ],
    );
  }
}
