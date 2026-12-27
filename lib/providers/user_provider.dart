import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/user_api_service.dart';

class UserProvider extends ChangeNotifier {
  final UserApiService _apiService;

  UserProvider({UserApiService? apiService})
      : _apiService = apiService ?? UserApiService();

  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<User> get users {
    if (_searchQuery.trim().isEmpty) {
      return List.unmodifiable(_users);
    }
    final query = _searchQuery.trim().toLowerCase();
    return List.unmodifiable(
      _users.where((user) => user.name.toLowerCase().contains(query)),
    );
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.fetchUsers();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Failed to load users. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    updateSearchQuery('');
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
