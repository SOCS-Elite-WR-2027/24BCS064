import '../../models/app_notification.dart';

abstract interface class NotificationService {
  Future<void> scheduleReminder(AppNotification notification);
}

class LocalNotificationService implements NotificationService {
  @override
  Future<void> scheduleReminder(AppNotification notification) async {}
}
