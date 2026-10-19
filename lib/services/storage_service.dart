import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact_model.dart';
import '../models/walk_record_model.dart';
import '../models/app_settings_model.dart';

/// Low-level wrapper around SharedPreferences for offline JSON persistence.
class StorageService {
  static const String _keyContacts = 'ufikile_contacts';
  static const String _keyWalkHistory = 'ufikile_walk_history';
  static const String _keyActiveWalk = 'ufikile_active_walk';
  static const String _keySettings = 'ufikile_settings';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  /// Initializes StorageService instance asynchronously
  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ───────── CONTACTS STORAGE ─────────

  Future<bool> saveContacts(List<Contact> contacts) async {
    final jsonList = contacts.map((c) => c.toJson()).toList();
    return await _prefs.setString(_keyContacts, jsonEncode(jsonList));
  }

  List<Contact> getContacts() {
    final jsonString = _prefs.getString(_keyContacts);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => Contact.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  // ───────── WALK HISTORY STORAGE ─────────

  Future<bool> saveWalkHistory(List<WalkRecord> history) async {
    final jsonList = history.map((w) => w.toJson()).toList();
    return await _prefs.setString(_keyWalkHistory, jsonEncode(jsonList));
  }

  List<WalkRecord> getWalkHistory() {
    final jsonString = _prefs.getString(_keyWalkHistory);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => WalkRecord.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  // ───────── ACTIVE WALK STORAGE ─────────

  Future<bool> saveActiveWalk(WalkRecord? walk) async {
    if (walk == null) {
      return await _prefs.remove(_keyActiveWalk);
    }
    return await _prefs.setString(_keyActiveWalk, jsonEncode(walk.toJson()));
  }

  WalkRecord? getActiveWalk() {
    final jsonString = _prefs.getString(_keyActiveWalk);
    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      return WalkRecord.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  // ───────── APP SETTINGS STORAGE ─────────

  Future<bool> saveSettings(AppSettings settings) async {
    return await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  AppSettings getSettings() {
    final jsonString = _prefs.getString(_keySettings);
    if (jsonString == null || jsonString.isEmpty) {
      return AppSettings.defaults();
    }

    try {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      return AppSettings.fromJson(jsonMap);
    } catch (e) {
      return AppSettings.defaults();
    }
  }
}
