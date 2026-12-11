import 'package:flutter/foundation.dart';

import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repo;
  SettingsProvider([SettingsRepository? repo]) : _repo = repo ?? SettingsRepository();

  AppSettings settings = AppSettings.defaults();

  Future<void> load() async {
    settings = await _repo.loadAll();
    notifyListeners();
  }

  Future<void> saveAll(Map<String, String> values) async {
    await _repo.setAll(values);
    await load();
  }
}
