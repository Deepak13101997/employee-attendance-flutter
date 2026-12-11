import 'package:flutter/foundation.dart';

import '../../data/repositories/admin_repository.dart';

/// Login நிலையை வைத்திருக்கும் ChangeNotifier.
/// notifyListeners() அழைத்தால் இதைக் "கேட்கும்" எல்லா screen-ம் மீண்டும் வரையப்படும்.
class AuthProvider extends ChangeNotifier {
  final AdminRepository _repo;
  AuthProvider([AdminRepository? repo]) : _repo = repo ?? AdminRepository();

  bool _loggedIn = false;
  bool get isLoggedIn => _loggedIn;

  Future<bool> login(String username, String password) async {
    final ok = await _repo.verify(username, password);
    _loggedIn = ok;
    notifyListeners();
    return ok;
  }

  void logout() {
    _loggedIn = false;
    notifyListeners();
  }

  Future<bool> changePassword(String current, String next) => _repo.changePassword(current, next);
}
