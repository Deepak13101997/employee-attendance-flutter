import '../database_helper.dart';
import '../models/attendance_models.dart';

/// attendance table-ஐ படிக்கும் பகுதி. (Phase 2-ல் check-in / check-out எழுதும் functions சேர்க்கப்படும்)
class AttendanceRepository {
  final DatabaseHelper _helper;
  AttendanceRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  /// ஒரு நாளுக்கான எல்லா active employees + அவர்களின் attendance (இல்லையெனில் status = null)
  Future<List<DaySheetRow>> daySheet(String day) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT e.id, e.emp_code, e.name, a.status, a.check_in, a.check_out,
             COALESCE(a.late_minutes, 0) AS late_minutes,
             COALESCE(a.overtime_minutes, 0) AS overtime_minutes
      FROM employees e
      LEFT JOIN attendance a ON a.emp_id = e.id AND a.date = ?
      WHERE e.active = 1
      ORDER BY e.emp_code
    ''', [day]);
    return rows.map(DaySheetRow.fromMap).toList();
  }

  /// ஒரு employee-ன் ஒரு மாத attendance வரிசைகள் (month = 'YYYY-MM', lastDay = மாதத்தின் கடைசி நாள் எண்)
  Future<List<MonthRow>> monthRows(int empId, String month, int lastDay) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT status, late_minutes, overtime_minutes FROM attendance '
      'WHERE emp_id = ? AND date BETWEEN ? AND ?',
      [empId, '$month-01', '$month-${lastDay.toString().padLeft(2, '0')}'],
    );
    return rows
        .map((r) => MonthRow(
              r['status'] as String,
              (r['late_minutes'] as num?)?.toInt() ?? 0,
              (r['overtime_minutes'] as num?)?.toInt() ?? 0,
            ))
        .toList();
  }
}
