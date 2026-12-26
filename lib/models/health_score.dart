enum RiskLevel { low, moderate, high, critical }

class HealthScore {
  const HealthScore({
    required this.overallScore,
    required this.categoryScores,
    required this.riskLevel,
    required this.missingItemCount,
    this.criticalIssues = const [],
  });

  final int overallScore;
  final Map<String, int> categoryScores;
  final RiskLevel riskLevel;
  final int missingItemCount;
  final List<String> criticalIssues;
}
