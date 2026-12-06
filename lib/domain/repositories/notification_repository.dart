import '../models/models.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> loadNotifications();
  Future<void> saveNotifications(List<AppNotification> notifications);
}
