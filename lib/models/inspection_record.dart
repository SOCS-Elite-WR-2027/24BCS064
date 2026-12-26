import 'checklist_item.dart';
import 'damage_observation.dart';
import 'document_record.dart';
import 'odometer_entry.dart';
import 'tyre_measurement.dart';
import 'vehicle_info.dart';

enum InspectionStatus { draft, complete }

class InspectionRecord {
  const InspectionRecord({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.vehicleLabel,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.vehicle,
    this.checklistItems = const [],
    this.damageObservations = const [],
    this.odometerEntries = const [],
    this.documents = const [],
    this.tyres = const [],
    this.completionRatio = 0.0,
  });

  final String id;
  final String userId;
  final String vehicleId;
  final String vehicleLabel;
  final InspectionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final VehicleInfo? vehicle;
  final List<ChecklistItem> checklistItems;
  final List<DamageObservation> damageObservations;
  final List<OdometerEntry> odometerEntries;
  final List<DocumentRecord> documents;
  final List<TyreMeasurement> tyres;
  final double completionRatio;

  double get calculatedCompletion {
    if (checklistItems.isEmpty) return completionRatio;
    final inspected = checklistItems
        .where((item) => item.rating != ItemRating.uninspected)
        .length;
    return inspected / checklistItems.length;
  }

  List<ChecklistItem> itemsForCategory(InspectionCategory category) =>
      checklistItems.where((item) => item.category == category).toList();

  double categoryCompletion(InspectionCategory category) {
    final items = itemsForCategory(category);
    if (items.isEmpty) return 0.0;
    final done = items.where((i) => i.rating != ItemRating.uninspected).length;
    return done / items.length;
  }

  InspectionRecord copyWith({
    String? vehicleLabel,
    InspectionStatus? status,
    DateTime? updatedAt,
    VehicleInfo? vehicle,
    List<ChecklistItem>? checklistItems,
    List<DamageObservation>? damageObservations,
    List<OdometerEntry>? odometerEntries,
    List<DocumentRecord>? documents,
    List<TyreMeasurement>? tyres,
  }) {
    final nextItems = checklistItems ?? this.checklistItems;
    final inspected = nextItems
        .where((item) => item.rating != ItemRating.uninspected)
        .length;
    final nextRatio = nextItems.isEmpty ? completionRatio : inspected / nextItems.length;
    return InspectionRecord(
      id: id,
      userId: userId,
      vehicleId: vehicleId,
      vehicleLabel: vehicleLabel ?? this.vehicleLabel,
      status: status ?? (nextRatio >= 1.0 && nextItems.isNotEmpty
          ? InspectionStatus.complete
          : this.status),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      vehicle: vehicle ?? this.vehicle,
      checklistItems: nextItems,
      damageObservations: damageObservations ?? this.damageObservations,
      odometerEntries: odometerEntries ?? this.odometerEntries,
      documents: documents ?? this.documents,
      tyres: tyres ?? this.tyres,
      completionRatio: nextRatio,
    );
  }
}
