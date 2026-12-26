enum ObservationSource { aiObservation, confirmedInspection }

class DamageObservation {
  const DamageObservation({
    required this.id,
    required this.source,
    required this.label,
    required this.severity,
    this.confidence,
    this.photoPath,
    this.notes = '',
  });

  final String id;
  final ObservationSource source;
  final String label;
  final String severity;
  final double? confidence;
  final String? photoPath;
  final String notes;
}
