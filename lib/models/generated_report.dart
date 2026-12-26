import 'buying_recommendation.dart';

class GeneratedReport {
  const GeneratedReport({
    required this.id,
    required this.inspectionId,
    required this.generatedAt,
    required this.pdfPath,
    required this.summaryScore,
    required this.recommendation,
  });

  final String id;
  final String inspectionId;
  final DateTime generatedAt;
  final String pdfPath;
  final int summaryScore;
  final RecommendationVerdict recommendation;
}
