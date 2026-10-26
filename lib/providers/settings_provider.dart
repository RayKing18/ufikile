import 'package:flutter/foundation.dart';
import '../models/app_settings_model.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storageService;
  late AppSettings _settings;

  SettingsProvider(this._storageService) {
    _loadSettings();
  }

  AppSettings get settings => _settings;
  String get userName => _settings.userName;
  bool get isRegistered => _settings.userName.trim().isNotEmpty;

  void _loadSettings() {
    _settings = _storageService.getSettings();
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _settings = _settings.copyWith(userName: name.trim());
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }
}
