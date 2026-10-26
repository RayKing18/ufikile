import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact_model.dart';
import '../models/walk_record_model.dart';
import '../models/app_settings_model.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static const String _contactsKey = 'ufikile_contacts';
  static const String _walkHistoryKey = 'ufikile_walk_history';
  static const String _settingsKey = 'ufikile_settings';

  // Contacts
  List<Contact> getContacts() {
    final String? jsonString = _prefs.getString(_contactsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Contact.fromJson(json)).toList();
  }

  Future<void> saveContacts(List<Contact> contacts) async {
    final String jsonString = jsonEncode(contacts.map((c) => c.toJson()).toList());
    await _prefs.setString(_contactsKey, jsonString);
  }

  // Walk History
  List<WalkRecord> getWalkHistory() {
    final String? jsonString = _prefs.getString(_walkHistoryKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => WalkRecord.fromJson(json)).toList();
  }

  Future<void> saveWalkRecord(WalkRecord record) async {
    final history = getWalkHistory();
    history.insert(0, record);
    final String jsonString = jsonEncode(history.map((w) => w.toJson()).toList());
    await _prefs.setString(_walkHistoryKey, jsonString);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(_walkHistoryKey);
  }

  // Settings
  AppSettings getSettings() {
    final String? jsonString = _prefs.getString(_settingsKey);
    if (jsonString == null) return AppSettings.defaults();
    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    return AppSettings.fromJson(jsonMap);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final String jsonString = jsonEncode(settings.toJson());
    await _prefs.setString(_settingsKey, jsonString);
  }
}
