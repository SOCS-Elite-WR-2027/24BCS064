enum DocumentType { rc, insurance, puc, service, vin, ownership }

enum VerificationStatus { unverified, manualChecked, unavailable }

extension DocumentTypeX on DocumentType {
  String get displayName => switch (this) {
        DocumentType.rc => 'Registration Certificate (RC)',
        DocumentType.insurance => 'Insurance Policy',
        DocumentType.puc => 'Pollution Under Control (PUC)',
        DocumentType.service => 'Service Records',
        DocumentType.vin => 'Vehicle Identification Number (VIN)',
        DocumentType.ownership => 'Ownership Information',
      };

  bool get isSensitive =>
      this == DocumentType.rc ||
      this == DocumentType.insurance ||
      this == DocumentType.ownership;
}

class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.type,
    required this.officialStatus,
    this.extractedFields = const {},
    this.filePath,
    this.expiryDate,
  });

  final String id;
  final DocumentType type;
  final VerificationStatus officialStatus;
  final Map<String, String> extractedFields;
  final String? filePath;
  final DateTime? expiryDate;

  DocumentRecord copyWith({
    VerificationStatus? officialStatus,
    Map<String, String>? extractedFields,
    String? filePath,
    DateTime? expiryDate,
  }) {
    return DocumentRecord(
      id: id,
      type: type,
      officialStatus: officialStatus ?? this.officialStatus,
      extractedFields: extractedFields ?? this.extractedFields,
      filePath: filePath ?? this.filePath,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}
