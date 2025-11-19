import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cvunic_frontend/core/constants/app_constants.dart';

/// Secure storage service for sensitive data
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();
  
  final _storage = const FlutterSecureStorage(
    webOptions: WebOptions(
      dbName: 'cvunic_secure_storage',
      publicKey: 'cvunic_public_key',
    ),
  );
  
  // Auth token operations
  Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.storageKeyToken, value: token);
  }
  
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.storageKeyToken);
  }
  
  Future<void> deleteToken() async {
    await _storage.delete(key: AppConstants.storageKeyToken);
  }
  
  // User data operations
  Future<void> saveUserData(String userData) async {
    await _storage.write(key: AppConstants.storageKeyUser, value: userData);
  }
  
  Future<String?> getUserData() async {
    return await _storage.read(key: AppConstants.storageKeyUser);
  }
  
  Future<void> deleteUserData() async {
    await _storage.delete(key: AppConstants.storageKeyUser);
  }
  
  // Clear all data (logout)
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
  
  // Generic operations
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }
  
  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }
  
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }
}
