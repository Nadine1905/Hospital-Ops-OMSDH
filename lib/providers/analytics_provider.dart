import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/models/analytics_model.dart';
import 'package:hospital_ops_mobile/services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();

  List<AnalyticsRecord> _records = [];
  int _alertCount = 0;

  List<AnalyticsRecord> get records => _records;
  int get alertCount => _alertCount;

  AnalyticsProvider() {
    _service.streamAnalytics().listen((data) {
      _records = data;
      notifyListeners();
    });
    _loadAlertCount();
  }

  Future<void> _loadAlertCount() async {
    _alertCount = await _service.getAlertCount();
    notifyListeners();
  }
}
