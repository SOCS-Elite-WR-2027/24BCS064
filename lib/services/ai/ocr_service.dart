abstract interface class OcrService {
  Future<Map<String, String>> extractFields(String documentPath);
}

class ManualFallbackOcrService implements OcrService {
  @override
  Future<Map<String, String>> extractFields(String documentPath) async => const {};
}
