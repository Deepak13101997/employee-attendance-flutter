# Employee Attendance - Flutter (Android)

Python KivyMD app-ன் Flutter migration. **Phase 1**: foundation + DB + Login + Dashboard + Employees + Settings + old data import.

முழு வழிகாட்டி (தமிழ்): `docs/PHASE1_GUIDE_TA.md`

## Quick start (Windows PowerShell)
    flutter create --org com.myapp --project-name employee_attendance --platforms=android employee_attendance
    # இந்த zip-ல் உள்ள lib\ folder + pubspec.yaml-ஐ புதிய project-க்குள் copy (overwrite)
    cd employee_attendance
    Remove-Item test\widget_test.dart
    flutter pub get
    flutter run

Default login: admin / admin123  (பழைய DB import செய்தால் பழைய password)
Test data: samples/attendance_sample.db  (login: admin / admin123)
