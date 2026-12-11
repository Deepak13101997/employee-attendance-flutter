import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/app_settings.dart';

/// settings table-க்கான படிக்க/எழுத (Python: get_setting / set_setting)
class SettingsRepository {
  final DatabaseHelper _helper;
  SettingsRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  Future<AppSettings> loadAll() async {
    final db = await _helper.database;
    final rows = await db.query('settings');
    return AppSettings({for (final r in rows) r['key'] as String: r['value'] as String});
  }

  /// பல settings-ஐ ஒரே transaction-ல் சேமி (பாதி சேமித்து நிற்காது)
  Future<void> setAll(Map<String, String> values) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      for (final e in values.entries) {
        // replace = key இருந்தால் மாற்று, இல்லையெனில் சேர்.
        // (பழைய Android-ல் UPSERT இல்லாததால் ON CONFLICT பயன்படுத்தவில்லை)
        await txn.insert('settings', {'key': e.key, 'value': e.value},
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
