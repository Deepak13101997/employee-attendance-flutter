import 'package:sqflite/sqflite.dart';

import '../../core/app_exception.dart';
import '../database_helper.dart';
import '../models/employee.dart';

/// employees table-க்கான CRUD (Python: database.py-ன் employees பகுதி)
class EmployeeRepository {
  final DatabaseHelper _helper;
  EmployeeRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  /// active employees; search = id / name / phone-ல் தேடு
  Future<List<Employee>> fetchAll({String search = ''}) async {
    final db = await _helper.database;
    final like = '%${search.trim()}%';
    final rows = await db.query(
      'employees',
      where: 'active = 1 AND (emp_code LIKE ? OR name LIKE ? OR phone LIKE ?)',
      whereArgs: [like, like, like], // ? இடங்களுக்கு மதிப்பு - SQL injection தடுப்பு
      orderBy: 'emp_code',
    );
    return rows.map(Employee.fromMap).toList();
  }

  /// அடுத்த Employee ID: EMP001, EMP002 ...
  Future<String> nextCode() async {
    final db = await _helper.database;
    final rows = await db.query('employees', columns: ['emp_code']);
    var max = 0;
    for (final r in rows) {
      final code = r['emp_code'] as String;
      if (code.startsWith('EMP')) {
        final n = int.tryParse(code.substring(3));
        if (n != null && n > max) max = n;
      }
    }
    return 'EMP${(max + 1).toString().padLeft(3, '0')}';
  }

  /// id இருந்தால் update, இல்லையெனில் insert
  Future<void> save(Employee e) async {
    final db = await _helper.database;
    try {
      if (e.id != null) {
        await db.update('employees', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
      } else {
        await db.insert('employees', e.toMap());
      }
    } on DatabaseException catch (ex) {
      if (ex.isUniqueConstraintError()) {
        throw const AppException('Employee ID already exists');
      }
      rethrow;
    }
  }

  /// employee + அவரது attendance/advances அனைத்தும் நீங்கும் (ON DELETE CASCADE)
  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }
}
