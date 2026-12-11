import 'package:flutter/foundation.dart';

import '../../services/attendance_service.dart';

class DashboardProvider extends ChangeNotifier {
  final AttendanceService _service;
  DashboardProvider([AttendanceService? service]) : _service = service ?? AttendanceService();

  DashboardStats? stats;
  bool loading = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      stats = await _service.dashboardStats();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
