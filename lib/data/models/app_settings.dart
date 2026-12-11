import '../../core/constants.dart';

/// settings table (key/value) -ஐ வகை-பாதுகாப்புடன் (typed) படிக்க உதவும் class.
class AppSettings {
  final Map<String, String> values;
  const AppSettings(this.values);

  factory AppSettings.defaults() => AppSettings(Map.of(AppConstants.defaultSettings));

  String text(String key) => values[key] ?? AppConstants.defaultSettings[key] ?? '';

  /// எண்ணாக மாற்ற முடியாவிட்டால் default மதிப்பு
  double number(String key) =>
      double.tryParse(text(key)) ?? double.parse(AppConstants.defaultSettings[key]!);

  String get shiftStart => text('shift_start');
  String get shiftEnd => text('shift_end');
  int get graceMinutes => number('grace_minutes').toInt();
  double get halfDayHours => number('half_day_hours');
  double get standardHours => number('standard_hours');
  double get lateFine => number('late_fine');
  double get otMultiplier => number('ot_multiplier');

  /// Python முறை: Mon=0 ... Sun=6, -1 = விடுமுறை இல்லை.
  /// (Dart-ன் DateTime.weekday Mon=1..Sun=7 - அதனால் கணக்கிடும்போது -1 செய்வோம்.)
  int get weeklyOff => number('weekly_off').toInt();
  String get currency => text('currency');
}
