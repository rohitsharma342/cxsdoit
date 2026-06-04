import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/data_service.dart';

class ContactsProvider extends ChangeNotifier {
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _statusFilter = 'All';

  List<Contact> get contacts => _filteredContacts.isEmpty && _searchQuery.isEmpty && _statusFilter == 'All'
      ? _contacts
      : _filteredContacts;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  int get totalContacts => _contacts.length;
  int get activeContacts => _contacts.where((c) => c.status == 'Active').length;
  int get leadContacts => _contacts.where((c) => c.status == 'Lead').length;

  Future<void> loadContacts() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _contacts = DataService.mockContacts;
    _filteredContacts = _contacts;
    _isLoading = false;
    notifyListeners();
  }

  void searchContacts(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByStatus(String status) {
    _statusFilter = status;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredContacts = _contacts.where((contact) {
      final matchesSearch = _searchQuery.isEmpty ||
          contact.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          contact.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          contact.company.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || contact.status == _statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
    notifyListeners();
  }

  Future<void> addContact(Contact contact) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _contacts.insert(0, contact);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateContact(Contact contact) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      _applyFilters();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteContact(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _contacts.removeWhere((c) => c.id == id);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = 'All';
    _filteredContacts = _contacts;
    notifyListeners();
  }
}
