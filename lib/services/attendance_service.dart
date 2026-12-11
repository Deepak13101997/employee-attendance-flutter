import '../core/date_helper.dart';
import '../data/models/app_settings.dart';
import '../data/repositories/attendance_repository.dart';
import '../data/repositories/employee_repository.dart';
import '../data/repositories/settings_repository.dart';

/// ஒரு employee-ன் ஒரு மாதக் கணக்கு (Python: month_counts() dict)
class MonthCounts {
  final int workingDays, present, half, absent, late, otMinutes;
  const MonthCounts({
    required this.workingDays,
    required this.present,
    required this.half,
    required this.absent,
    required this.late,
    required this.otMinutes,
  });
}

/// Dashboard-ல் காட்டும் எண்கள் (Python: dashboard_stats() dict)
class DashboardStats {
  final int total, present, half, absent, late;
  final double pct;
  final String month;
  final int mPresent, mHalf, mAbsent, mLate;
  final double mPct;
  const DashboardStats({
    required this.total,
    required this.present,
    required this.half,
    required this.absent,
    required this.late,
    required this.pct,
    required this.month,
    required this.mPresent,
    required this.mHalf,
    required this.mAbsent,
    required this.mLate,
    required this.mPct,
  });
}

/// Attendance business logic. Phase 1: படிக்கும் / கணக்கிடும் பகுதி மட்டும்.
/// Phase 2-ல்: checkIn, checkOut, mark சேர்ப்போம்.
class AttendanceService {
  final EmployeeRepository _employees;
  final AttendanceRepository _attendance;
  final SettingsRepository _settings;

  AttendanceService({
    EmployeeRepository? employees,
    AttendanceRepository? attendance,
    SettingsRepository? settings,
  })  : _employees = employees ?? EmployeeRepository(),
        _attendance = attendance ?? AttendanceRepository(),
        _settings = settings ?? SettingsRepository();

  /// மாதத்தின் வேலை நாட்கள் = மொத்த நாட்கள் - வாராந்திர விடுமுறை நாட்கள்.
  /// weeklyOff: Python முறை (Mon=0..Sun=6). Dart weekday: Mon=1..Sun=7 → அதனால் (weekday - 1).
  int workingDays(int year, int month, int weeklyOff, {int? lastDay}) {
    var n = DateHelper.daysInMonth(year, month);
    if (lastDay != null && lastDay < n) n = lastDay;
    var count = 0;
    for (var d = 1; d <= n; d++) {
      final pythonWeekday = DateTime(year, month, d).weekday - 1;
      if (pythonWeekday != weeklyOff) count++;
    }
    return count;
  }

  /// Python: month_counts(emp_id, month, upto_today)
  Future<MonthCounts> monthCounts(int empId, String month, AppSettings s, {bool uptoToday = false}) async {
    final ym = DateHelper.parseMonth(month);
    final last = DateHelper.daysInMonth(ym.year, ym.month);
    final today = DateTime.now();
    // நடப்பு மாதமாக இருந்தால் இன்று வரை மட்டுமே கணக்கிடு (எதிர்கால நாட்கள் Absent ஆகாது)
    final cutoff = (uptoToday && today.year == ym.year && today.month == ym.month) ? today.day : last;
    final wd = workingDays(ym.year, ym.month, s.weeklyOff, lastDay: cutoff);

    final rows = await _attendance.monthRows(empId, month, last);
    final present = rows.where((r) => r.status == 'Present').length;
    final half = rows.where((r) => r.status == 'Half Day').length;
    final absent = wd - present - half;
    return MonthCounts(
      workingDays: wd,
      present: present,
      half: half,
      absent: absent < 0 ? 0 : absent,
      late: rows.where((r) => r.lateMinutes > 0).length,
      otMinutes: rows.fold<int>(0, (sum, r) => sum + r.overtimeMinutes),
    );
  }

  double _pct(num part, num whole) =>
      whole == 0 ? 0.0 : double.parse((part * 100 / whole).toStringAsFixed(1));

  /// Dashboard எண்கள் (Python: dashboard_stats)
  Future<DashboardStats> dashboardStats([DateTime? when]) async {
    final now = when ?? DateTime.now();
    final day = DateHelper.day(now);
    final month = DateHelper.month(now);
    final settings = await _settings.loadAll();
    final emps = await _employees.fetchAll();
    final sheet = await _attendance.daySheet(day);

    final total = emps.length;
    final present = sheet.where((r) => r.status == 'Present').length;
    final half = sheet.where((r) => r.status == 'Half Day').length;
    final late = sheet.where((r) => r.lateMinutes > 0).length;

    var mp = 0, mh = 0, ma = 0, ml = 0, wdTotal = 0;
    for (final e in emps) {
      final c = await monthCounts(e.id!, month, settings, uptoToday: true);
      mp += c.present;
      mh += c.half;
      ma += c.absent;
      ml += c.late;
      wdTotal += c.workingDays;
    }

    return DashboardStats(
      total: total,
      present: present,
      half: half,
      absent: total - present - half,
      late: late,
      pct: _pct(present + half, total),
      month: month,
      mPresent: mp,
      mHalf: mh,
      mAbsent: ma,
      mLate: ml,
      mPct: _pct(mp + mh, wdTotal),
    );
  }
}
