import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../data/database_helper.dart';

/// Import முடிவின் சுருக்கம்
class ImportSummary {
  final int employees, attendance, advances;
  final String backupPath; // பழைய (தற்போதைய) DB-ன் பாதுகாப்பு நகல்
  const ImportSummary(this.employees, this.attendance, this.advances, this.backupPath);
}

/// பழைய Python app-ன் attendance.db-ஐ இந்த app-க்குள் கொண்டுவரும் service.
/// Flutter DB-ன் schema = Python DB-ன் schema (அதே table, அதே column) என்பதால்
/// file-ஐ அப்படியே மாற்றி வைத்தால் போதும்; id-கள், relationships எல்லாம் அப்படியே இருக்கும்.
class BackupService {
  static const _requiredTables = ['employees', 'attendance'];

  Future<ImportSummary> importDatabase(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const AppException('Selected file not found');
    }

    // 1) தேர்ந்தெடுத்த file உண்மையான attendance DB தானா என்று சோதி (படிக்க-மட்டும் முறையில்)
    Database? probe;
    try {
      probe = await openDatabase(sourcePath, readOnly: true);
      final names = (await probe.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'"))
          .map((r) => r['name'] as String)
          .toSet();
      for (final t in _requiredTables) {
        if (!names.contains(t)) {
          throw AppException("This is not an Attendance database ('$t' table missing)");
        }
      }
    } on DatabaseException {
      throw const AppException('Selected file is not a valid SQLite database');
    } finally {
      await probe?.close();
    }

    // 2) தற்போதைய DB-ஐ மூடி, பாதுகாப்பு நகல் எடு
    final helper = DatabaseHelper.instance;
    final dbPath = await helper.getPath();
    await helper.close();

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final backupPath = p.join(p.dirname(dbPath), 'backup_before_import_$stamp.db');
    final current = File(dbPath);
    if (await current.exists()) {
      await current.copy(backupPath);
    }

    // 3) பழைய -wal / -shm / -journal மிச்சங்களை நீக்கி, புதிய file-ஐ நகலெடு
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final leftover = File('$dbPath$suffix');
      if (await leftover.exists()) await leftover.delete();
    }
    await source.copy(dbPath);

    // 4) மீண்டும் திற (இப்போது _prepare இல்லாத table / default settings-ஐ சேர்க்கும்) → எண்ணிக்கை
    final db = await helper.database;
    Future<int> count(String table) async =>
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $table')) ?? 0;

    return ImportSummary(
      await count('employees'),
      await count('attendance'),
      await count('advances'),
      backupPath,
    );
  }
}
