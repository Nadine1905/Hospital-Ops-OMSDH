import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/models/notification_model.dart';
import 'package:hospital_ops_mobile/services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<AppNotificationModel> _notifications = [];
  bool _isLoading = false;

  List<AppNotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  NotificationProvider() {
    _service.streamNotifications().listen((data) {
      _notifications = data;
      notifyListeners();
    });
  }

  Future<void> markAsRead(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.markAsRead(id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsUnread(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.markAsUnread(id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
