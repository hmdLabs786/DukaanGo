import 'dart:convert';

import '../../core/constants/storage_keys.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/notification_repository.dart';
import '../sample_data/sample_catalog_data.dart';
import '../services/local_storage_service.dart';

class LocalNotificationRepository implements NotificationRepository {
  final LocalStorageService _storage;

  const LocalNotificationRepository(this._storage);

  @override
  Future<List<AppNotification>> loadNotifications() async {
    final raw = _storage.getString(StorageKeys.notificationsList);
    if (raw == null || raw.isEmpty) {
      final initial = SampleCatalogData.initialNotifications();
      await saveNotifications(initial);
      return initial;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return list;
    } catch (_) {
      return SampleCatalogData.initialNotifications();
    }
  }

  @override
  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final encoded = jsonEncode(notifications.map((e) => e.toJson()).toList());
    await _storage.setString(StorageKeys.notificationsList, encoded);
  }
}
