import '../../models/app_notification.dart';
import '../../models/generated_report.dart';
import '../../models/inspection_record.dart';

abstract interface class LocalDbRepository {
  Future<List<InspectionRecord>> getInspections();
  Future<void> saveInspection(InspectionRecord record);
  Future<void> deleteInspection(String id);
  Future<List<GeneratedReport>> getReports();
  Future<void> saveReport(GeneratedReport report);
  Future<void> deleteReport(String id);
  Future<List<AppNotification>> getNotifications();
  Future<void> saveNotification(AppNotification notification);
}
