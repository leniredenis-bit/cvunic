import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cvunic_frontend/features/auth/data/auth_api_service.dart';
import 'package:cvunic_frontend/shared/models/user_model.dart';
import 'package:cvunic_frontend/shared/services/storage_service.dart';

/// Authentication state
enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
}

/// Authentication provider using ChangeNotifier
class AuthProvider with ChangeNotifier {
  final AuthApiService _authApi = AuthApiService();
  final StorageService _storage = StorageService();
  
  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;
  
  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  
  /// Initialize auth state from storage
  Future<void> initialize() async {
    _setStatus(AuthStatus.loading);
    
    try {
      final token = await _storage.getToken();
      final userData = await _storage.getUserData();
      
      if (token != null && userData != null) {
        _user = UserModel.fromJson(jsonDecode(userData));
        _setStatus(AuthStatus.authenticated);
      } else {
        _setStatus(AuthStatus.unauthenticated);
      }
    } catch (e) {
      _setStatus(AuthStatus.unauthenticated);
    }
  }
  
  /// Register new user
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    _setStatus(AuthStatus.loading);
    _errorMessage = null;
    
    try {
      final response = await _authApi.register(
        email: email,
        password: password,
        name: name,
      );
      
      _user = response.user;
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }
  
  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    _errorMessage = null;
    
    try {
      final response = await _authApi.login(
        email: email,
        password: password,
      );
      
      _user = response.user;
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }
  
  /// Logout user
  Future<void> logout() async {
    _setStatus(AuthStatus.loading);
    
    try {
      await _authApi.logout();
    } finally {
      _user = null;
      _errorMessage = null;
      _setStatus(AuthStatus.unauthenticated);
    }
  }
  
  /// Refresh user data
  Future<void> refreshUser() async {
    try {
      _user = await _authApi.getCurrentUser();
      notifyListeners();
    } catch (e) {
      // Handle error silently or logout
      debugPrint('Failed to refresh user: $e');
    }
  }
  
  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
