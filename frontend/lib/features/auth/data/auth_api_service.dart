import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:cvunic_frontend/core/constants/api_constants.dart';
import 'package:cvunic_frontend/core/network/api_client.dart';
import 'package:cvunic_frontend/shared/models/user_model.dart';
import 'package:cvunic_frontend/shared/services/storage_service.dart';

/// API service for authentication operations
class AuthApiService {
  final _apiClient = ApiClient();
  final _storage = StorageService();
  
  /// Register a new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _apiClient.client.post(
        ApiConstants.authRegister,
        data: {
          'email': email,
          'password': password,
          'name': name,
        },
      );
      
      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(response.data);
        
        // Save token and user data
        await _storage.saveToken(authResponse.token);
        await _storage.saveUserData(jsonEncode(authResponse.user.toJson()));
        
        return authResponse;
      } else {
        throw Exception(response.data['error'] ?? 'Registration failed');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  
  /// Login with email and password
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.client.post(
        ApiConstants.authLogin,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        
        // Save token and user data
        await _storage.saveToken(authResponse.token);
        await _storage.saveUserData(jsonEncode(authResponse.user.toJson()));
        
        return authResponse;
      } else {
        throw Exception(response.data['error'] ?? 'Login failed');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  
  /// Logout current user
  Future<void> logout() async {
    try {
      await _apiClient.client.post(ApiConstants.authLogout);
      // Clear local storage regardless of API response
      await _storage.clearAll();
    } catch (e) {
      // Clear storage even if API call fails
      await _storage.clearAll();
    }
  }
  
  /// Get current user information
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _apiClient.client.get(ApiConstants.authMe);
      
      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data['user']);
        
        // Update stored user data
        await _storage.saveUserData(jsonEncode(user.toJson()));
        
        return user;
      } else {
        throw Exception('Failed to get user information');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  
  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storage.getToken();
    return token != null;
  }
}
