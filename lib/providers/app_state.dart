import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  String _selectedCategory = 'All';
  String _searchText = '';

  String get selectedCategory => _selectedCategory;
  String get searchText => _searchText;

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchText(String value) {
    final normalized = value.trim();
    if (_searchText == normalized) return;
    _searchText = normalized;
    notifyListeners();
  }
}
