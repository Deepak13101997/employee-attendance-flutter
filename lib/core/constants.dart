/// ஆப் முழுவதும் பயன்படும் நிலையான மதிப்புகள்.
/// Python-ல் config.py செய்த வேலையை இந்த file செய்கிறது.
class AppConstants {
  AppConstants._(); // private constructor: இந்த class-ஐ object ஆக உருவாக்க முடியாது

  static const String appName = 'Employee Attendance';

  /// DB file பெயர் - பழைய Python app-ல் இருந்த அதே பெயர் (attendance.db)
  static const String dbName = 'attendance.db';

  /// DB version. எதிர்காலத்தில் table மாற்றினால் இதை 2, 3... என உயர்த்துவோம்.
  static const int dbVersion = 1;

  // பழைய config.py-ல் இருந்த DEFAULT_ADMIN
  static const String defaultAdminUser = 'admin';
  static const String defaultAdminPassword = 'admin123';

  /// பழைய database.py-ன் DEFAULT_SETTINGS - அதே key, அதே மதிப்பு
  static const Map<String, String> defaultSettings = {
    'shift_start': '09:00',
    'shift_end': '18:00',
    'grace_minutes': '10', // shift_start + grace-க்குப் பிறகு வந்தால் மட்டுமே Late
    'half_day_hours': '4.5', // இதற்குக் குறைவாக வேலை செய்தால் Half Day
    'standard_hours': '8', // OT hourly rate கணக்கிட
    'late_fine': '50', // ஒவ்வொரு Late-க்கும் பிடித்தம்
    'ot_multiplier': '1.5',
    'weekly_off': '6', // Python முறை: Mon=0 ... Sun=6, -1 = விடுமுறை இல்லை
    'currency': 'Rs.',
  };
}
