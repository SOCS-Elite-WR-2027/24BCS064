class RepairEstimate {
  const RepairEstimate({
    required this.minCost,
    required this.maxCost,
    required this.breakdown,
    required this.disclaimer,
  });

  final double minCost;
  final double maxCost;
  final Map<String, String> breakdown;
  final String disclaimer;
}
