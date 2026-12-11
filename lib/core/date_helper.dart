import 'app_exception.dart';

/// தேதி / நேரம் தொடர்பான உதவி functions.
/// DB-யில் தேதி 'YYYY-MM-DD' ஆகவும், நேரம் 'HH:MM' ஆகவும், மாதம் 'YYYY-MM' ஆகவும் சேமிக்கப்படும்
/// (பழைய Python app-ம் அப்படியே - அதனால் data பொருந்தும்).
class DateHelper {
  DateHelper._();

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// DateTime -> '2026-12-08'
  static String day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// DateTime -> '2026-12'
  static String month(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}';

  /// '2026-12-08' -> DateTime. தவறென்றால் AppException.
  static DateTime parseDay(String value) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (m == null) throw const AppException('Date must be YYYY-MM-DD');
    final y = int.parse(m.group(1)!);
    final mo = int.parse(m.group(2)!);
    final d = int.parse(m.group(3)!);
    final dt = DateTime(y, mo, d);
    // 2026-02-31 போன்றவை 03-03 ஆக மாறிவிடும்; அதைக் கண்டுபிடிக்க இந்த சோதனை
    if (dt.year != y || dt.month != mo || dt.day != d) {
      throw const AppException('Date must be YYYY-MM-DD');
    }
    return dt;
  }

  /// '2026-12' -> (year: 2026, month: 12)   (Dart 3 "record")
  static ({int year, int month}) parseMonth(String value) {
    final m = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value.trim());
    if (m == null) throw const AppException('Month must be YYYY-MM');
    final y = int.parse(m.group(1)!);
    final mo = int.parse(m.group(2)!);
    if (mo < 1 || mo > 12) throw const AppException('Month must be YYYY-MM');
    return (year: y, month: mo);
  }

  /// '9:5' போன்றவற்றை ஏற்காது; '9:15' / '09:15' -> '09:15'. தவறென்றால் null.
  static String? tryNormTime(String value) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final mi = int.parse(m.group(2)!);
    if (h > 23 || mi > 59) return null;
    return '${_two(h)}:${_two(mi)}';
  }

  /// Python-ன் norm_time போல: காலி என்றால் இப்போதைய நேரம்.
  static String normTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      final now = DateTime.now();
      return '${_two(now.hour)}:${_two(now.minute)}';
    }
    final r = tryNormTime(value);
    if (r == null) {
      throw const AppException('Time must be HH:MM (24-hour), e.g. 09:15');
    }
    return r;
  }

  /// 'HH:MM' -> நிமிடங்கள் (09:30 -> 570)
  static int minutes(String hm) {
    final p = hm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  /// மாதத்தில் எத்தனை நாள். DateTime(y, m+1, 0) = அடுத்த மாதத்தின் "0-ம் நாள்" = இந்த மாதத்தின் கடைசி நாள்.
  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// 'Tue, 08 Dec 2026'
  static String pretty(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${_two(d.day)} ${_months[d.month - 1]} ${d.year}';
}
