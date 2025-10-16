import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

/// Provider for managing current user profile data
class UserProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasUser => _currentUser != null;

  /// Load user profile by ID
  Future<void> loadUser(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      final user = await _databaseService.getUser(userId);
      _currentUser = user;
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user profile: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update current user profile
  Future<void> updateCurrentUser(UserModel user) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _databaseService.updateUser(user);
      _currentUser = user;
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to update user profile: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Set current user without database update
  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  /// Clear current user data
  void clearUser() {
    _currentUser = null;
    _clearError();
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  /// Set error message
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
}