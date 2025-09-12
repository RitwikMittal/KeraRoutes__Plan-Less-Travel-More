// mobile_app/lib/features/authentication/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import '../../../core/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    try {
      await ApiService.initialize();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token != null) {
        final response = await ApiService.getCurrentUser();
        if (response['success']) {
          _currentUser = User.fromJson(response['data']);
          _isAuthenticated = true;
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }

  Future<bool> register(UserRegistration userData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.register(userData);
      
      if (response['success']) {
        // Don't automatically log in after registration
        // Just return success to show message and navigate back to login
        _setLoading(false);
        return true;
      } else {
        _setError(response['error'] ?? 'Registration failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Registration failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.login(email, password);
      
      if (response['success']) {
        // Get user data after successful login
        final userResponse = await ApiService.getCurrentUser();
        if (userResponse['success']) {
          _currentUser = User.fromJson(userResponse['data']);
          _isAuthenticated = true;
          await _saveUserToStorage();
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response['error'] ?? 'Login failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _isAuthenticated = false;
    await ApiService.clearAuthToken();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('auth_token');
    
    notifyListeners();
  }

  Future<void> _saveUserToStorage() async {
    if (_currentUser != null) {
      final prefs = await SharedPreferences.getInstance();
      // Save user data if needed in the future
      await prefs.setString('user_id', _currentUser!.userId);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}