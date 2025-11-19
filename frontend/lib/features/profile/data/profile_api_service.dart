import 'package:dio/dio.dart';
import 'package:cvunic_frontend/core/constants/api_constants.dart';
import 'package:cvunic_frontend/core/network/api_client.dart';
import 'package:cvunic_frontend/shared/models/profile_model.dart';

/// API service for profile operations
class ProfileApiService {
  final _apiClient = ApiClient();
  
  /// Get user profile with all related data
  Future<ProfileModel> getProfile() async {
    try {
      final response = await _apiClient.client.get(ApiConstants.userProfile);
      
      if (response.statusCode == 200) {
        return ProfileModel.fromJson(response.data['profile']);
      } else {
        throw Exception('Failed to get profile');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  
  /// Update user profile
  Future<ProfileModel> updateProfile({
    String? name,
    String? label,
    String? summary,
    String? phone,
    String? website,
    Map<String, dynamic>? location,
  }) async {
    try {
      final data = <String, dynamic>{};
      
      if (name != null) data['name'] = name;
      if (label != null) data['label'] = label;
      if (summary != null) data['summary'] = summary;
      if (phone != null) data['phone'] = phone;
      if (website != null) data['website'] = website;
      if (location != null) data['location'] = location;
      
      final response = await _apiClient.client.put(
        ApiConstants.userProfile,
        data: data,
      );
      
      if (response.statusCode == 200) {
        return ProfileModel.fromJson(response.data['profile']);
      } else {
        throw Exception('Failed to update profile');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
