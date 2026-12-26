enum RecommendationVerdict {
  recommended,
  buyOnlyAfterRepairs,
  avoidBuying,
}

class BuyingRecommendation {
  const BuyingRecommendation({
    required this.verdict,
    required this.reasons,
    this.safetyBlockers = const [],
  });

  final RecommendationVerdict verdict;
  final List<String> reasons;
  final List<String> safetyBlockers;
}
