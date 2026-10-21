import 'package:flutter/foundation.dart';
import '../models/contact_model.dart';
import '../services/storage_service.dart';

/// Provider managing emergency contacts list state and offline persistence.
class ContactsProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<Contact> _contacts = [];

  ContactsProvider(this._storageService) {
    _loadContacts();
  }

  /// Unmodifiable view of saved emergency contacts
  List<Contact> get contacts => List.unmodifiable(_contacts);

  /// Primary designated emergency contact (if assigned)
  Contact? get primaryContact {
    try {
      return _contacts.firstWhere((c) => c.isPrimary);
    } catch (_) {
      return _contacts.isNotEmpty ? _contacts.first : null;
    }
  }

  /// Returns list of all phone numbers for multi-recipient SMS dispatch
  List<String> get allPhoneNumbers =>
      _contacts.map((c) => c.phoneNumber).where((p) => p.trim().isNotEmpty).toList();

  /// Loads contacts from local SharedPreferences
  void _loadContacts() {
    _contacts = _storageService.getContacts();
    notifyListeners();
  }

  /// Adds a new emergency contact
  Future<void> addContact(Contact contact) async {
    // If first contact or set as primary, unmark existing primary
    if (_contacts.isEmpty || contact.isPrimary) {
      _contacts = _contacts.map((c) => c.copyWith(isPrimary: false)).toList();
      _contacts.add(contact.copyWith(isPrimary: true));
    } else {
      _contacts.add(contact);
    }

    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }

  /// Updates an existing contact
  Future<void> updateContact(Contact updatedContact) async {
    final index = _contacts.indexWhere((c) => c.id == updatedContact.id);
    if (index == -1) return;

    if (updatedContact.isPrimary) {
      _contacts = _contacts.map((c) => c.copyWith(isPrimary: false)).toList();
    }

    _contacts[index] = updatedContact;
    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }

  /// Removes a contact by ID
  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);

    // If primary was deleted, reassign first remaining contact as primary
    if (_contacts.isNotEmpty && !_contacts.any((c) => c.isPrimary)) {
      _contacts[0] = _contacts[0].copyWith(isPrimary: true);
    }

    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }

  /// Sets a specific contact as the primary recipient
  Future<void> setPrimaryContact(String id) async {
    _contacts = _contacts.map((c) {
      return c.copyWith(isPrimary: c.id == id);
    }).toList();

    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }
}
