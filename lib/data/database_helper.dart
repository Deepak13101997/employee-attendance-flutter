import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import '../core/password_hasher.dart';

/// SQLite database-ஐத் திறக்கும் / உருவாக்கும் ஒரே இடம் (Singleton).
/// Python-ல் database.py-ன் get_conn() + init_db() செய்த வேலை.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._(); // ஆப் முழுவதும் ஒரே object

  Database? _db;
  Future<Database>? _opening; // இரண்டு இடங்கள் ஒரே நேரத்தில் திறக்க முயன்றால் ஒரே முயற்சி மட்டும்

  /// DB தயாராக இருந்தால் அதைத் தரும்; இல்லையெனில் திறக்கும்.
  Future<Database> get database {
    final existing = _db;
    if (existing != null) return Future.value(existing);
    return _opening ??= _open();
  }

  /// DB file-ன் முழு path (Android-ல்: /data/data/<app>/databases/attendance.db)
  Future<String> getPath() async => p.join(await getDatabasesPath(), AppConstants.dbName);

  Future<Database> _open() async {
    try {
      final path = await getPath();
      final db = await openDatabase(
        path,
        version: AppConstants.dbVersion,
        // ON DELETE CASCADE வேலை செய்ய இது கட்டாயம் (Python: PRAGMA foreign_keys = ON)
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        // ஒவ்வொரு முறை திறக்கும்போதும்: table இல்லையெனில் உருவாக்கு, default data சேர்
        // → புதிய DB-க்கும், import செய்த பழைய Python DB-க்கும் ஒரே code வேலை செய்யும்.
        onOpen: _prepare,
      );
      _db = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  // பழைய database.py-ன் SCHEMA - அதே columns (அதனால் import பொருந்தும்). IF NOT EXISTS = ஏற்கனவே இருந்தால் தொடாது.
  static const List<String> _schema = [
    '''CREATE TABLE IF NOT EXISTS admin (
         id INTEGER PRIMARY KEY CHECK (id = 1),
         username TEXT NOT NULL, salt TEXT NOT NULL, pw_hash TEXT NOT NULL)''',
    '''CREATE TABLE IF NOT EXISTS employees (
         id INTEGER PRIMARY KEY AUTOINCREMENT,
         emp_code TEXT UNIQUE NOT NULL, name TEXT NOT NULL, phone TEXT,
         designation TEXT, basic_salary REAL NOT NULL DEFAULT 0,
         join_date TEXT, active INTEGER NOT NULL DEFAULT 1)''',
    '''CREATE TABLE IF NOT EXISTS attendance (
         id INTEGER PRIMARY KEY AUTOINCREMENT,
         emp_id INTEGER NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
         date TEXT NOT NULL, check_in TEXT, check_out TEXT,
         status TEXT NOT NULL DEFAULT 'Present',
         late_minutes INTEGER NOT NULL DEFAULT 0,
         overtime_minutes INTEGER NOT NULL DEFAULT 0,
         UNIQUE(emp_id, date))''',
    '''CREATE TABLE IF NOT EXISTS advances (
         id INTEGER PRIMARY KEY AUTOINCREMENT,
         emp_id INTEGER NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
         month TEXT NOT NULL, amount REAL NOT NULL, note TEXT,
         created_at TEXT DEFAULT CURRENT_TIMESTAMP)''',
    'CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    // புதிய (Python-ல் இல்லாத) index: தேதி வாரியான query வேகமாக
    'CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(date)',
  ];

  Future<void> _prepare(Database db) async {
    // sqflite-ல் execute() ஒரு நேரத்தில் ஒரே SQL statement மட்டுமே → loop
    for (final sql in _schema) {
      await db.execute(sql);
    }

    // Default settings (INSERT OR IGNORE = ஏற்கனவே இருந்தால் மாற்றாது)
    for (final e in AppConstants.defaultSettings.entries) {
      await db.execute('INSERT OR IGNORE INTO settings(key, value) VALUES (?, ?)', [e.key, e.value]);
    }

    // Admin இல்லையெனில் மட்டும் default admin / admin123 உருவாக்கு
    final admins = await db.rawQuery('SELECT 1 FROM admin LIMIT 1');
    if (admins.isEmpty) {
      final salt = PasswordHasher.generateSalt();
      final hash = await PasswordHasher.hash(AppConstants.defaultAdminPassword, salt);
      await db.insert('admin', {
        'id': 1,
        'username': AppConstants.defaultAdminUser,
        'salt': salt,
        'pw_hash': hash,
      });
    }
  }

  /// DB-ஐ மூடு (import செய்யும் முன் file-ஐ மாற்ற இது தேவை)
  Future<void> close() async {
    final db = _db;
    _db = null;
    await db?.close();
  }
}
