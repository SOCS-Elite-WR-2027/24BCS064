import 'dart:convert';

import 'in_memory_db_repository.dart';

/// Cross-platform store stub with JSON snapshot export/backup helper.
/// Swap with SQLite (`drift` / `sqflite`) on Android and IndexedDB on Web once packages are enabled.
class LocalJsonDbRepository extends InMemoryDbRepository {
  Future<String> exportBackupJson() async {
    final inspections = await getInspections();
    final reports = await getReports();
    final notifications = await getNotifications();
    return jsonEncode({
      'exportedAt': DateTime.now().toIso8601String(),
      'inspectionCount': inspections.length,
      'inspections': inspections
          .map(
            (i) => {
              'id': i.id,
              'vehicleLabel': i.vehicleLabel,
              'status': i.status.name,
              'completionRatio': i.calculatedCompletion,
              'updatedAt': i.updatedAt.toIso8601String(),
            },
          )
          .toList(),
      'reports': reports
          .map(
            (r) => {
              'id': r.id,
              'inspectionId': r.inspectionId,
              'summaryScore': r.summaryScore,
              'recommendation': r.recommendation.name,
              'generatedAt': r.generatedAt.toIso8601String(),
            },
          )
          .toList(),
      'notifications': notifications
          .map(
            (n) => {
              'id': n.id,
              'title': n.title,
              'type': n.type.name,
              'isRead': n.isRead,
            },
          )
          .toList(),
    });
  }
}
