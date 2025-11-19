import 'package:flutter/foundation.dart';
import 'package:cvunic_frontend/features/profile/data/profile_api_service.dart';
import 'package:cvunic_frontend/shared/models/profile_model.dart';

/// Profile state
enum ProfileStatus {
  initial,
  loading,
  loaded,
  updating,
  error,
}

/// Profile provider using ChangeNotifier
class ProfileProvider with ChangeNotifier {
  final ProfileApiService _profileApi = ProfileApiService();
  
  ProfileStatus _status = ProfileStatus.initial;
  ProfileModel? _profile;
  String? _errorMessage;
  
  ProfileStatus get status => _status;
  ProfileModel? get profile => _profile;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ProfileStatus.loading || _status == ProfileStatus.updating;
  
  /// Load user profile
  Future<void> loadProfile() async {
    _setStatus(ProfileStatus.loading);
    _errorMessage = null;
    
    try {
      _profile = await _profileApi.getProfile();
      _setStatus(ProfileStatus.loaded);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setStatus(ProfileStatus.error);
    }
  }
  
  /// Update profile
  Future<bool> updateProfile({
    String? name,
    String? label,
    String? summary,
    String? phone,
    String? website,
    Map<String, dynamic>? location,
  }) async {
    _setStatus(ProfileStatus.updating);
    _errorMessage = null;
    
    try {
      _profile = await _profileApi.updateProfile(
        name: name,
        label: label,
        summary: summary,
        phone: phone,
        website: website,
        location: location,
      );
      _setStatus(ProfileStatus.loaded);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setStatus(ProfileStatus.error);
      return false;
    }
  }
  
  void _setStatus(ProfileStatus status) {
    _status = status;
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
