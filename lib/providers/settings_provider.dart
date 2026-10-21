import 'package:flutter/foundation.dart';
import '../models/app_settings_model.dart';
import '../services/storage_service.dart';

/// Provider managing app settings state and configuration persistence.
class SettingsProvider extends ChangeNotifier {
  final StorageService _storageService;
  late AppSettings _settings;

  SettingsProvider(this._storageService) {
    _loadSettings();
  }

  /// Current app configuration
  AppSettings get settings => _settings;

  void _loadSettings() {
    _settings = _storageService.getSettings();
    notifyListeners();
  }

  /// Updates entire settings model
  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates accelerometer shake sensitivity threshold
  Future<void> setShakeSensitivity(double threshold) async {
    _settings = _settings.copyWith(shakeSensitivity: threshold);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates grace period warning duration in seconds
  Future<void> setGracePeriodSeconds(int seconds) async {
    _settings = _settings.copyWith(gracePeriodSeconds: seconds);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggles automatic emergency SMS dispatch on timer expiry
  Future<void> toggleAutoSms(bool enabled) async {
    _settings = _settings.copyWith(autoSmsEnabled: enabled);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates custom emergency SMS template string
  Future<void> setCustomSmsTemplate(String template) async {
    _settings = _settings.copyWith(customSmsTemplate: template);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }
}
