import 'package:flutter/material.dart';
import '../../../shared/models/education_model.dart';
import '../data/education_api_service.dart';

enum EducationStatus { initial, loading, loaded, creating, updating, deleting, error }

class EducationProvider extends ChangeNotifier {
  final EducationApiService _apiService = EducationApiService();
  
  List<EducationModel> _education = [];
  EducationStatus _status = EducationStatus.initial;
  String? _errorMessage;

  List<EducationModel> get education => _education;
  EducationStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == EducationStatus.loading;

  Future<void> loadEducation() async {
    _status = EducationStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _education = await _apiService.getEducation();
      _status = EducationStatus.loaded;
    } catch (e) {
      _status = EducationStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> createEducation({
    required String institution,
    required String area,
    required String studyType,
    required DateTime startDate,
    DateTime? endDate,
    bool isCurrent = false,
    String? grade,
    List<String>? courses,
  }) async {
    _status = EducationStatus.creating;
    _errorMessage = null;
    notifyListeners();

    try {
      final newEducation = await _apiService.createEducation(
        institution: institution,
        area: area,
        studyType: studyType,
        startDate: startDate,
        endDate: endDate,
        isCurrent: isCurrent,
        grade: grade,
        courses: courses,
      );
      
      _education.insert(0, newEducation);
      _status = EducationStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = EducationStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEducation(String id, Map<String, dynamic> data) async {
    _status = EducationStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _apiService.updateEducation(id, data);
      
      final index = _education.indexWhere((e) => e.id == id);
      if (index != -1) {
        _education[index] = updated;
      }
      
      _status = EducationStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = EducationStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEducation(String id) async {
    _status = EducationStatus.deleting;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteEducation(id);
      _education.removeWhere((e) => e.id == id);
      _status = EducationStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = EducationStatus.error;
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
