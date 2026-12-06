import 'package:flutter/foundation.dart';

import '../../domain/models/models.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _notificationRepository;

  NotificationProvider(this._notificationRepository);

  bool _isLoading = false;
  List<AppNotification> _notifications = [];

  bool get isLoading => _isLoading;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await _notificationRepository.loadNotifications();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNotification({
    required String title,
    required String body,
    String type = 'order',
    String? relatedOrderId,
  }) async {
    final notification = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      timestamp: DateTime.now(),
      isRead: false,
      relatedOrderId: relatedOrderId,
    );
    _notifications.insert(0, notification);
    await _notificationRepository.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _notificationRepository.saveNotifications(_notifications);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _notificationRepository.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> clearAll() async {
    _notifications = [];
    await _notificationRepository.saveNotifications(_notifications);
    notifyListeners();
  }
}
