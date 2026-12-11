# Employee Attendance App — Flutter Migration (Android) — வழிகாட்டி

> Phase 1 = அடித்தளம் + DB + பழைய data import + Login + Dashboard + Employees + Settings

---

## 1. உங்கள் பழைய Python app-ல் என்ன இருக்கிறது (நான் படித்தது)

| பகுதி | பழைய file | Flutter-ல் எங்கே | Phase |
|---|---|---|---|
| DB (5 tables: admin, employees, attendance, advances, settings) | `database.py` | `data/database_helper.dart` + `data/repositories/*` | **1** |
| Admin login (PBKDF2-SHA256, 120000 சுற்று) | `database.py` | `core/password_hasher.dart`, `admin_repository.dart` | **1** |
| Dashboard எண்கள் | `attendance_service.py` | `services/attendance_service.dart` | **1** |
| Employees CRUD | `screens.py` | `features/employees/*` | **1** |
| Settings + password மாற்றம் | `screens.py` | `features/settings/*` | **1** |
| Check-in / Check-out / Late / Half-day / OT | `attendance_service.py` | `AttendanceService` விரிவு | 2 |
| Salary + Advance | `salary_service.py` | `services/salary_service.dart` | 3 |
| Daily/Monthly/Employee reports, CSV/Excel | `report_service.py` | `services/report_service.dart` | 4 |
| PDF Salary slip | `salary_service.py` | `services/pdf_service.dart` | 4 |

**முக்கிய முடிவு:** Flutter app-ன் SQLite schema = பழைய Python schema (அதே table, அதே column).
அதனால் migration என்பது "data-வை convert செய்வது" அல்ல — **பழைய `attendance.db` file-ஐ அப்படியே import செய்வது**. id-கள், relationships, settings, admin password எல்லாம் அப்படியே வரும்.

---

## 2. App Idea (உங்கள் சொந்த பயன்பாட்டுக்கு)

**"Offline Staff Attendance & Salary Manager"** — internet தேவையில்லை, data உங்கள் phone-லேயே.

பழைய features அனைத்தும் + mobile-க்கு ஏற்ற மேம்பாடுகள் (பிந்தைய phases-ல்):
- ஒரு தட்டலில் Check-in / Check-out; "அனைவரும் Present" (bulk mark)
- Salary slip PDF → WhatsApp-ல் நேரடியாக share
- Backup / Restore (phone-லிருந்து export)
- App lock (fingerprint), Dark mode, மாத calendar view, charts

---

## 3. Architecture

```
┌──────────────────────── UI (features/*) ────────────────────────┐
│  Screens (Widgets)  ◄── watch/read ──  Providers (ChangeNotifier) │
└───────────────────────────────┬─────────────────────────────────┘
                                │
                  ┌─────────────▼─────────────┐
                  │  Services (business logic) │  ← late/half-day/salary விதிகள்
                  └─────────────┬─────────────┘
                                │
                  ┌─────────────▼─────────────┐
                  │ Repositories (SQL queries) │
                  └─────────────┬─────────────┘
                                │
                  ┌─────────────▼─────────────┐
                  │ DatabaseHelper (sqflite)   │ → attendance.db (பழைய schema)
                  └───────────────────────────┘
```

விதி: **UI நேரடியாக SQL எழுதாது; SQL மட்டும் Repository-ல்; கணக்கு/விதிகள் Service-ல்.**
(பழைய app-ல் `screens.py` ↔ `*_service.py` ↔ `database.py` என்றே இருந்தது — அதே சிந்தனை.)

State management: **Provider** (எளிமையானது; கற்றுக்கொள்ள ஏற்றது).

### Folder structure

```
employee_attendance/
├─ pubspec.yaml                      ← dependencies (Python-ன் requirements.txt போல)
├─ samples/attendance_sample.db      ← test-க்கான பழைய-வடிவ DB
├─ docs/PHASE1_GUIDE_TA.md
└─ lib/
   ├─ main.dart                      ← நுழைவு
   ├─ app.dart                       ← Providers + Theme + Login/Home தேர்வு
   ├─ core/                          ← பொதுவான கருவிகள்
   │   ├─ constants.dart  app_theme.dart  app_exception.dart
   │   ├─ date_helper.dart  password_hasher.dart  ui_helpers.dart
   ├─ data/
   │   ├─ database_helper.dart       ← DB திறப்பு + schema
   │   ├─ models/  employee.dart  app_settings.dart  attendance_models.dart
   │   └─ repositories/  admin_ employee_ settings_ attendance_repository.dart
   ├─ services/  attendance_service.dart  backup_service.dart
   ├─ features/
   │   ├─ auth/  login_screen.dart  auth_provider.dart
   │   ├─ home/  home_shell.dart      ← Bottom Navigation
   │   ├─ dashboard/  dashboard_screen.dart  dashboard_provider.dart
   │   ├─ employees/  employees_screen.dart  employee_form_screen.dart  employee_provider.dart
   │   └─ settings/  settings_screen.dart  settings_provider.dart
   └─ shared/  stat_card.dart
```

---

## 4. Windows 11 Setup (ஒரு முறை மட்டும்) — PowerShell

```powershell
# 1) கருவிகள்
winget install --id Git.Git -e
winget install --id Google.AndroidStudio -e
winget install --id Microsoft.VisualStudioCode -e

# 2) Flutter SDK (path-ல் space இருக்கக்கூடாது)
mkdir C:\src
git clone https://github.com/flutter/flutter.git -b stable C:\src\flutter

# 3) PATH-ல் சேர் (பிறகு PowerShell-ஐ மூடி மீண்டும் திற)
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\src\flutter\bin", "User")

# 4) Windows Developer Mode ON (plugins-க்கு தேவை) - திறக்கும் window-ல் "Developer Mode" ON
start ms-settings:developers

# 5) VS Code extension
code --install-extension Dart-Code.flutter
```

**Android Studio** திறந்து: *More Actions → SDK Manager → SDK Tools* → ✔ **Android SDK Command-line Tools**, ✔ **Android SDK Platform-Tools** → Apply.

```powershell
flutter doctor --android-licenses     # எல்லாவற்றுக்கும் y
flutter doctor                        # எல்லாம் ✔ ஆக இருக்க வேண்டும் (Android toolchain, VS Code)
```

**Phone-ல் run செய்ய:** Settings → About phone → *Build number* 7 முறை தட்டு → Developer options → **USB debugging ON** → USB-ல் இணை → phone-ல் "Allow".
```powershell
flutter devices        # உங்கள் phone தெரிய வேண்டும்
```
(Emulator வேண்டுமெனில்: Android Studio → Device Manager → Create Device.)

---

## 5. Project உருவாக்கம் + Phase 1 code நிறுவல்

```powershell
cd C:\dev        # (இல்லையெனில்: mkdir C:\dev)
flutter create --org com.myapp --project-name employee_attendance --platforms=android employee_attendance
```

பிறகு இந்த zip-ல் உள்ளவற்றை **புதிய project-க்குள் copy (overwrite)** செய்:
- `lib\` folder (முழுவதும்)
- `pubspec.yaml`
- (விருப்பம்) `samples\`, `docs\`

```powershell
cd C:\dev\employee_attendance
Remove-Item test\widget_test.dart      # default test பழைய MyApp-ஐக் குறிப்பதால் நீக்கு
flutter pub get
code .                                  # VS Code-ல் திற
flutter run                             # phone / emulator-ல் ஓடும்
```

**முதல் முறை** build 3–10 நிமிடம் ஆகலாம் (Gradle download). Debug mode-ல் முதல் தொடக்கம் / login 2–5 வினாடி ஆகலாம் (password hash 120000 சுற்று) — Release build-ல் வேகமாக இருக்கும்.

VS Code-ல்: `r` = hot reload, `R` = hot restart, `q` = நிறுத்து.

**Login:** `admin` / `admin123` (புதிய DB). பழைய DB import செய்தால் → உங்கள் பழைய password.

---

## 6. பழைய Python data-வை migrate செய்வது (படிப்படியாக)

1. உங்கள் PC-ல் பழைய app ஓடிய folder-ல் `data\attendance.db` இருக்கும் (நான் பெற்ற zip-ல் அந்த folder காலியாக இருந்தது — உங்கள் உண்மையான file உங்கள் PC-ல்தான் உள்ளது).
2. **பழைய Python app-ஐ மூடு** (DB-ல் எழுதிக்கொண்டிருக்கக் கூடாது). `attendance.db`-ஐ ஒரு copy எடுத்து பத்திரப்படுத்து.
3. Phone-க்கு அனுப்பு — இரண்டில் ஒன்று:
   - USB இணைத்து File Explorer-ல் phone → *Download* folder-ல் paste, **அல்லது**
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" push "C:\path\to\data\attendance.db" /sdcard/Download/
   ```
4. App → **Settings → Data migration → IMPORT OLD attendance.db** → file தேர்ந்தெடு.
5. "Import successful" + எண்ணிக்கை (Employees / Attendance / Advances) → பழைய PC app-ல் உள்ள எண்ணிக்கையுடன் ஒப்பிடு.
6. மீண்டும் login (பழைய admin password).

பாதுகாப்பு: import-க்கு முன் தற்போதைய DB தானாக `backup_before_import_<நேரம்>.db` ஆக சேமிக்கப்படும். தவறான file தேர்ந்தால் ("employees table missing") import நிராகரிக்கப்படும்.

**முதலில் risk இல்லாமல் test செய்ய:** `samples\attendance_sample.db` (4 employees, 232 attendance, 1 advance; admin/admin123) — இதை phone-க்கு அனுப்பி import செய்து பார்.

---

## 7. Development Plan

| Phase | உள்ளடக்கம் | முடிவில் நீங்கள் செய்ய முடிவது |
|---|---|---|
| **1 (இது)** | Setup, DB, import, Login, Dashboard, Employees, Settings | பழைய data phone-ல்; employees நிர்வகிக்கலாம் |
| **2** | Attendance screen: தேதி தேர்வு, Check-in/out (time picker), Present/Absent/Half Day, Late/OT, "அனைவரும் Present", employee history | தினசரி attendance phone-லேயே |
| **3** | Salary: `calculate()` port, Advance, detail sheet. Python-உடன் எண்களை ஒப்பிடும் test | சம்பளக் கணக்கு |
| **4** | Reports (Daily/Monthly/Employee), CSV/Excel export, PDF salary slip (தமிழ் font), WhatsApp share | Reports + slip |
| **5** | Backup/Restore export, App lock (fingerprint), மாத calendar, charts, local reminders | பாதுகாப்பு + வசதி |
| **6** | App icon/name, release signing, `flutter build apk --release` | நிரந்தரமாக phone-ல் install |

**Phase 3-ல் சரிபார்க்க (Python-ல் கணக்கிட்ட மதிப்புகள், sample DB, மாதம் 2026-11):**

| Emp | Net | Present | Half | Absent | Late |
|---|---|---|---|---|---|
| EMP001 | 22212.50 | 22 | 2 | 1 | 2 |
| EMP002 | 19320.00 | 19 | 4 | 2 | 3 |
| EMP003 | 12550.00 | 18 | 2 | 5 | 4 |
| EMP004 | 15235.00 | 20 | 1 | 4 | 4 |

Flutter-ன் கணக்கு இவற்றுடன் ஒத்துப்போக வேண்டும்.

---

## 8. Python பின்னணி உள்ளவர்களுக்கு: Dart/Flutter முக்கியக் கருத்துகள்

| Python | Dart | குறிப்பு |
|---|---|---|
| `x = 5` | `var x = 5;` / `final x = 5;` | `final` = ஒருமுறை மட்டும் மதிப்பு |
| `def f(a, b=1)` | `void f(int a, {int b = 1})` | `{}` = named parameters |
| `None` | `null`; வகைக்குப் பின் `?` (`String?`) | null-safety: `?` இல்லாதது null ஆகாது |
| `f"{a}"` | `'$a'` / `'${a.x}'` | |
| `async def` / `await` | `Future<T> f() async` / `await` | கிட்டத்தட்ட ஒன்றே |
| `dict` / `list` | `Map<K,V>` / `List<T>` | |
| `class A:` | `class A { }` | `_name` = private |
| `kv` file (UI) | Dart code-லேயே Widgets | "எல்லாமே Widget" |
| `self.ids.x.text` | `TextEditingController` | `.text` |
| `toast("...")` | `showSnack(context, "...")` | |
| `on_pre_enter` | `initState()` | |
| `MDDialog` | `showDialog` / `showModalBottomSheet` | |

**StatelessWidget** = மாறாத screen. **StatefulWidget** = மாறும் தரவு (`setState`).
**Provider**: `context.watch<X>()` = X மாறினால் மீண்டும் வரை; `context.read<X>()` = ஒருமுறை object எடு (button-click-ல்).
**`mounted`**: `await`-க்குப் பிறகு screen இன்னும் இருக்கிறதா என்று சோதிக்க — Flutter-ன் பொதுவான பிழை தவிர்ப்பு.

---

## 9. Code-ல் line-by-line விளக்கம்

ஒவ்வொரு file-லும் முக்கிய வரிகளுக்கு **தமிழ் comments** நேரடியாக code-லேயே உள்ளன (அதனால் code மாறினாலும் விளக்கம் தனியாகப் பிரியாது). படிக்க வேண்டிய வரிசை:

1. `core/constants.dart` → `core/date_helper.dart` (எளிய Dart)
2. `data/database_helper.dart` (DB திறப்பு, `_prepare`)
3. `data/models/employee.dart` (`fromMap` / `toMap`)
4. `data/repositories/employee_repository.dart` (SQL query-கள்)
5. `core/password_hasher.dart` (பழைய password-ஐ ஏற்கும் வழி)
6. `services/attendance_service.dart` (**weekday மாற்றம்:** Python Mon=0, Dart Mon=1 → `weekday - 1`)
7. `services/backup_service.dart` (migration)
8. `features/employees/*`, `features/settings/*` (UI)
9. `app.dart`, `home_shell.dart` (எல்லாவற்றையும் இணைக்கும் இடம்)

### சில முக்கிய வடிவமைப்பு முடிவுகள்
- **Upsert (`ON CONFLICT`) பயன்படுத்தவில்லை** — பழைய Android பதிப்புகளின் SQLite-ல் அது இல்லை; `ConflictAlgorithm.replace` பயன்படுத்தினோம். (Phase 2 attendance-க்கும் இதே முறை.)
- **`weekly_off` Python எண்ணிலேயே** சேமிப்பு (Mon=0..Sun=6) → பழைய data மாற்றாமல் செல்லும்; Dart-ல் கணக்கிடும்போது மட்டும் மாற்றம்.
- **பழைய password hash** அப்படியே பயன்படும் (PBKDF2, அதே salt) → import-க்குப் பிறகும் login வேலை செய்யும்.
- **DB திறக்கும்போது** `CREATE TABLE IF NOT EXISTS` → புதிய DB, import செய்த DB இரண்டுக்கும் ஒரே code.

---

## 10. Phase 1 சோதனைப் பட்டியல்

- [ ] `flutter run` → Login screen தெரிகிறது
- [ ] `admin / admin123` → Dashboard (Total 0)
- [ ] Employees → Add → சேமி → பட்டியலில் தெரிகிறது (ID தானாக EMP001)
- [ ] அதே ID-ஐ மீண்டும் சேர்த்தால் "Employee ID already exists"
- [ ] Edit, Delete (உறுதிப்படுத்தல்), Search
- [ ] Settings → நேரம்/எண்கள் மாற்றி Save → app-ஐ மூடித் திறந்தால் நிலைக்கிறது
- [ ] Password மாற்றம் → logout → புதிய password-ல் login
- [ ] **Import:** `attendance_sample.db` → "Employees 4, Attendance 232, Advances 1" → login → Dashboard-ல் மாத எண்கள் தெரிகின்றன
- [ ] Phone Dark mode → app இருண்ட தோற்றம்

## 11. பிரச்சனை தீர்வு

| பிழை | தீர்வு |
|---|---|
| `flutter` அறியப்படவில்லை | PATH சேர்த்த பிறகு PowerShell-ஐ மூடித் திற |
| `Building with plugins requires symlink support` | Developer Mode ON (படி 4) |
| `cmdline-tools component is missing` | Android Studio SDK Manager-ல் Command-line Tools நிறுவு |
| `withValues` / `Card.filled` இல்லை | `flutter upgrade` (Flutter ≥ 3.27 தேவை) |
| Import: "not a valid SQLite database" | தவறான file; `attendance.db` தேர்ந்தெடு |
| Phone `flutter devices`-ல் தெரியவில்லை | USB mode "File transfer"; USB debugging ON; phone-ல் Allow |
| Gradle பிழை முதல் முறை | இணையம் இருக்க வேண்டும்; `flutter clean` → `flutter run` |

---

## 12. இதில் சரிபார்த்தது / சரிபார்க்காதது (நேர்மையாக)

**சரிபார்த்தவை (Python-உடன் ஒப்பிட்டு):**
- PBKDF2 password hash: Dart வெளியீடு = பழைய Python app உருவாக்கிய admin hash ✔
- மாத வேலை-நாட்கள் கணக்கு: 48 combination (weekly-off × மாதம் × cutoff) ✔
- தேதி/நேரம் parse helpers ✔
- அனைத்து Dart files-ன் syntax ✔ (Dart 3.14)

**சரிபார்க்க முடியாதவை:** Flutter SDK / Android emulator இங்கு நிறுவ முடியாததால் முழு app compile செய்து ஓட்டிப் பார்க்கவில்லை (UI, sqflite, file_picker தொடர்புகள்). `flutter run`-ல் compile பிழை வந்தால் பிழைச் செய்தியை அப்படியே அனுப்புங்கள் — சரிசெய்து தருகிறேன்.
