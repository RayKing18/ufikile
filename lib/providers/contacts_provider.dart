import 'package:flutter/foundation.dart';
import '../models/contact_model.dart';
import '../services/storage_service.dart';

class ContactsProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<Contact> _contacts = [];

  ContactsProvider(this._storageService) {
    _loadContacts();
  }

  List<Contact> get contacts => List.unmodifiable(_contacts);
  List<Contact> get primaryContacts => _contacts.where((c) => c.isPrimary).toList();
  List<String> get allPhoneNumbers => _contacts.map((c) => c.phoneNumber).toList();
  Contact? get primaryContact => primaryContacts.isNotEmpty ? primaryContacts.first : null;

  void _loadContacts() {
    _contacts = _storageService.getContacts();
    notifyListeners();
  }

  Future<void> addContact(Contact contact) async {
    _contacts.add(contact);
    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }

  Future<void> togglePrimary(String id) async {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index != -1) {
      final current = _contacts[index];
      _contacts[index] = current.copyWith(isPrimary: !current.isPrimary);
      await _storageService.saveContacts(_contacts);
      notifyListeners();
    }
  }

  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
    await _storageService.saveContacts(_contacts);
    notifyListeners();
  }
}
