import '../../core/password_hasher.dart';
import '../database_helper.dart';

/// Admin login / password மாற்றம் (Python: verify_admin, change_password)
class AdminRepository {
  final DatabaseHelper _helper;
  AdminRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  Future<bool> verify(String username, String password) async {
    final db = await _helper.database;
    final rows = await db.query('admin', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return false;
    final row = rows.first;
    if (row['username'] != username.trim()) return false;
    return PasswordHasher.verify(password, row['salt'] as String, row['pw_hash'] as String);
  }

  /// தற்போதைய password சரியென்றால் மட்டும் புதிய salt + hash சேமி
  Future<bool> changePassword(String current, String next) async {
    final db = await _helper.database;
    final rows = await db.query('admin', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return false;
    final username = rows.first['username'] as String;
    if (!await verify(username, current)) return false;

    final salt = PasswordHasher.generateSalt();
    final hash = await PasswordHasher.hash(next, salt);
    await db.update('admin', {'salt': salt, 'pw_hash': hash}, where: 'id = 1');
    return true;
  }
}
