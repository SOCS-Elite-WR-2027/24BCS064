import '../../models/damage_observation.dart';

abstract interface class DamageAnalysisService {
  Future<List<DamageObservation>> analyzeImage(String imagePath);
}

class LocalDamageAnalysisService implements DamageAnalysisService {
  @override
  Future<List<DamageObservation>> analyzeImage(String imagePath) async => const [];
}
