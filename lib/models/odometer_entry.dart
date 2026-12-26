enum OdometerSource { dashboard, serviceRecord, puc }

class OdometerEntry {
  const OdometerEntry({
    required this.id,
    required this.recordedDate,
    required this.odometerKm,
    required this.source,
    this.notes = '',
  });

  final String id;
  final DateTime recordedDate;
  final int odometerKm;
  final OdometerSource source;
  final String notes;
}
