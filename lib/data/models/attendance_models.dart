/// ஒரு நாளின் attendance தாள் - ஒரு employee-க்கு ஒரு வரிசை (Python: day_sheet()).
class DaySheetRow {
  final int empId;
  final String empCode;
  final String name;
  final String? status; // null = இன்னும் mark செய்யவில்லை
  final String? checkIn;
  final String? checkOut;
  final int lateMinutes;
  final int overtimeMinutes;

  const DaySheetRow({
    required this.empId,
    required this.empCode,
    required this.name,
    this.status,
    this.checkIn,
    this.checkOut,
    this.lateMinutes = 0,
    this.overtimeMinutes = 0,
  });

  factory DaySheetRow.fromMap(Map<String, Object?> m) => DaySheetRow(
        empId: m['id'] as int,
        empCode: m['emp_code'] as String,
        name: m['name'] as String,
        status: m['status'] as String?,
        checkIn: m['check_in'] as String?,
        checkOut: m['check_out'] as String?,
        lateMinutes: (m['late_minutes'] as num?)?.toInt() ?? 0,
        overtimeMinutes: (m['overtime_minutes'] as num?)?.toInt() ?? 0,
      );
}

/// மாதக் கணக்குக்குத் தேவையான சுருக்கமான வரிசை
class MonthRow {
  final String status;
  final int lateMinutes;
  final int overtimeMinutes;
  const MonthRow(this.status, this.lateMinutes, this.overtimeMinutes);
}
