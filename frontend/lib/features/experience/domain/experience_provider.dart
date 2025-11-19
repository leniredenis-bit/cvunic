import 'package:flutter/material.dart';
import '../../../shared/models/experience_model.dart';
import '../data/experience_api_service.dart';

enum ExperienceStatus { initial, loading, loaded, creating, updating, deleting, error }

class ExperienceProvider extends ChangeNotifier {
  final ExperienceApiService _apiService = ExperienceApiService();
  
  List<ExperienceModel> _experiences = [];
  ExperienceStatus _status = ExperienceStatus.initial;
  String? _errorMessage;

  List<ExperienceModel> get experiences => _experiences;
  ExperienceStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ExperienceStatus.loading;

  Future<void> loadExperiences() async {
    _status = ExperienceStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _experiences = await _apiService.getExperiences();
      _status = ExperienceStatus.loaded;
    } catch (e) {
      _status = ExperienceStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> createExperience({
    required String position,
    required String company,
    String? location,
    required DateTime startDate,
    DateTime? endDate,
    bool isCurrent = false,
    String? description,
    List<String>? highlights,
  }) async {
    _status = ExperienceStatus.creating;
    _errorMessage = null;
    notifyListeners();

    try {
      final newExperience = await _apiService.createExperience(
        position: position,
        company: company,
        location: location,
        startDate: startDate,
        endDate: endDate,
        isCurrent: isCurrent,
        description: description,
        highlights: highlights,
      );
      
      _experiences.insert(0, newExperience);
      _status = ExperienceStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ExperienceStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateExperience(String id, {
    String? position,
    String? company,
    String? location,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    String? description,
    List<String>? highlights,
  }) async {
    _status = ExperienceStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _apiService.updateExperience(
        id,
        position: position,
        company: company,
        location: location,
        startDate: startDate,
        endDate: endDate,
        isCurrent: isCurrent,
        description: description,
        highlights: highlights,
      );
      
      final index = _experiences.indexWhere((e) => e.id == id);
      if (index != -1) {
        _experiences[index] = updated;
      }
      
      _status = ExperienceStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ExperienceStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExperience(String id) async {
    _status = ExperienceStatus.deleting;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteExperience(id);
      _experiences.removeWhere((e) => e.id == id);
      _status = ExperienceStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ExperienceStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
