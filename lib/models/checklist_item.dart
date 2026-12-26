enum ItemRating { uninspected, good, needsAttention, damaged }

enum InspectionCategory { exterior, interior, engine, mechanical, flood }

extension InspectionCategoryX on InspectionCategory {
  String get displayName => switch (this) {
        InspectionCategory.exterior => 'Exterior Inspection',
        InspectionCategory.interior => 'Interior Inspection',
        InspectionCategory.engine => 'Engine Inspection',
        InspectionCategory.mechanical => 'Mechanical Inspection',
        InspectionCategory.flood => 'Flood Damage Detection',
      };
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.category,
    required this.label,
    this.rating = ItemRating.uninspected,
    this.notes = '',
    this.isCritical = false,
    this.photoPaths = const [],
  });

  final String id;
  final InspectionCategory category;
  final String label;
  final ItemRating rating;
  final String notes;
  final bool isCritical;
  final List<String> photoPaths;

  ChecklistItem copyWith({
    ItemRating? rating,
    String? notes,
    List<String>? photoPaths,
  }) {
    return ChecklistItem(
      id: id,
      category: category,
      label: label,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      isCritical: isCritical,
      photoPaths: photoPaths ?? this.photoPaths,
    );
  }
}
