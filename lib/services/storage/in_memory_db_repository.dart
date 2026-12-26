import '../../models/app_notification.dart';
import '../../models/generated_report.dart';
import '../../models/inspection_record.dart';
import 'local_db_repository.dart';

class InMemoryDbRepository implements LocalDbRepository {
  final Map<String, InspectionRecord> _inspections = {};
  final Map<String, GeneratedReport> _reports = {};
  final List<AppNotification> _notifications = [];

  @override
  Future<List<InspectionRecord>> getInspections() async =>
      _inspections.values.toList(growable: false);

  @override
  Future<void> saveInspection(InspectionRecord record) async {
    _inspections[record.id] = record;
  }

  @override
  Future<void> deleteInspection(String id) async {
    _inspections.remove(id);
  }

  @override
  Future<List<GeneratedReport>> getReports() async =>
      _reports.values.toList(growable: false);

  @override
  Future<void> saveReport(GeneratedReport report) async {
    _reports[report.id] = report;
  }

  @override
  Future<void> deleteReport(String id) async {
    _reports.remove(id);
  }

  @override
  Future<List<AppNotification>> getNotifications() async =>
      List.unmodifiable(_notifications);

  @override
  Future<void> saveNotification(AppNotification notification) async {
    final idx = _notifications.indexWhere((n) => n.id == notification.id);
    if (idx >= 0) {
      _notifications[idx] = notification;
    } else {
      _notifications.add(notification);
    }
  }
}
