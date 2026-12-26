import '../../models/checklist_item.dart';
import '../../models/document_record.dart';
import '../../models/tyre_measurement.dart';

abstract final class AppConstants {
  static const String appName = 'Automobile';
  static const String brandName = 'BuyRight Auto';
  static const String appTitle = 'BuyRight Auto - Automobile';

  static const String hiddenDamageDisclaimer =
      'Photographs and automated observations cannot reveal all hidden mechanical or structural damage.';
  static const String officialVerificationUnavailable =
      'Official government registry verification is unavailable in offline mode. Verify documents directly before purchase.';
  static const String repairCostDisclaimer =
      'Estimated repair costs are indicative only. Actual expenses depend on workshop inspection, parts availability, and location.';
  static const String odometerCaution =
      'Inconsistent readings indicate risk factors only and do not constitute proof of tampering without reliable evidence.';

  static const List<String> fuelTypes = [
    'Petrol',
    'Diesel',
    'CNG',
    'Electric',
    'Hybrid',
  ];

  static const List<String> transmissions = [
    'Manual',
    'Automatic',
    'AMT',
    'CVT',
    'DCT',
  ];

  static List<ChecklistItem> buildDefaultChecklist() {
    var seq = 0;
    ChecklistItem item(
      InspectionCategory category,
      String label, {
      bool isCritical = false,
    }) {
      seq++;
      return ChecklistItem(
        id: '${category.name}_$seq',
        category: category,
        label: label,
        isCritical: isCritical,
      );
    }

    return [
      // Exterior (Prompt 7)
      item(InspectionCategory.exterior, 'Front and rear bumpers'),
      item(InspectionCategory.exterior, 'Bonnet and boot'),
      item(InspectionCategory.exterior, 'Doors and windows'),
      item(InspectionCategory.exterior, 'Headlights and taillights', isCritical: true),
      item(InspectionCategory.exterior, 'Paint condition'),
      item(InspectionCategory.exterior, 'Scratches and dents'),
      item(InspectionCategory.exterior, 'Rust and corrosion', isCritical: true),
      item(InspectionCategory.exterior, 'Panel alignment', isCritical: true),
      // Interior (Prompt 8)
      item(InspectionCategory.interior, 'Seats condition'),
      item(InspectionCategory.interior, 'Dashboard condition'),
      item(InspectionCategory.interior, 'Steering wheel wear'),
      item(InspectionCategory.interior, 'Seat belts', isCritical: true),
      item(InspectionCategory.interior, 'Airbags warning indicators', isCritical: true),
      item(InspectionCategory.interior, 'Infotainment system'),
      item(InspectionCategory.interior, 'AC cooling performance'),
      item(InspectionCategory.interior, 'Power windows'),
      item(InspectionCategory.interior, 'Carpets and trim'),
      item(InspectionCategory.interior, 'Water damage signs', isCritical: true),
      // Engine (Prompt 9)
      item(InspectionCategory.engine, 'Engine oil level and condition', isCritical: true),
      item(InspectionCategory.engine, 'Coolant level and condition', isCritical: true),
      item(InspectionCategory.engine, 'Oil or fluid leaks', isCritical: true),
      item(InspectionCategory.engine, 'Battery condition'),
      item(InspectionCategory.engine, 'Belts condition'),
      item(InspectionCategory.engine, 'Hoses condition'),
      item(InspectionCategory.engine, 'Unusual engine sounds', isCritical: true),
      item(InspectionCategory.engine, 'Exhaust smoke', isCritical: true),
      item(InspectionCategory.engine, 'Engine warning lights', isCritical: true),
      // Mechanical (Prompt 10)
      item(InspectionCategory.mechanical, 'Brakes performance', isCritical: true),
      item(InspectionCategory.mechanical, 'Suspension condition', isCritical: true),
      item(InspectionCategory.mechanical, 'Tyres condition', isCritical: true),
      item(InspectionCategory.mechanical, 'Steering response', isCritical: true),
      item(InspectionCategory.mechanical, 'Clutch operation'),
      item(InspectionCategory.mechanical, 'Gearbox shifting', isCritical: true),
      item(InspectionCategory.mechanical, 'Wheel alignment'),
      item(InspectionCategory.mechanical, 'Transmission performance', isCritical: true),
      // Flood Damage (Prompt 12)
      item(InspectionCategory.flood, 'Interior or boot watermarks', isCritical: true),
      item(InspectionCategory.flood, 'Under-seat or bracket rust', isCritical: true),
      item(InspectionCategory.flood, 'Persistent moisture or dampness', isCritical: true),
      item(InspectionCategory.flood, 'Damaged electrical components', isCritical: true),
      item(InspectionCategory.flood, 'Unusual interior odours'),
      item(InspectionCategory.flood, 'Mud or silt deposits', isCritical: true),
      item(InspectionCategory.flood, 'Connector corrosion', isCritical: true),
    ];
  }

  static List<DocumentRecord> buildDefaultDocuments() {
    return DocumentType.values
        .map(
          (type) => DocumentRecord(
            id: 'doc_${type.name}',
            type: type,
            officialStatus: VerificationStatus.unavailable,
          ),
        )
        .toList();
  }

  static List<TyreMeasurement> buildDefaultTyres() {
    return TyrePosition.values
        .map((position) => TyreMeasurement(position: position))
        .toList();
  }
}
