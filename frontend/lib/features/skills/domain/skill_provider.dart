import 'package:flutter/material.dart';
import '../../../shared/models/skill_model.dart';
import '../data/skill_api_service.dart';

enum SkillStatus { initial, loading, loaded, creating, updating, deleting, error }

class SkillProvider extends ChangeNotifier {
  final SkillApiService _apiService = SkillApiService();
  
  List<SkillModel> _skills = [];
  SkillStatus _status = SkillStatus.initial;
  String? _errorMessage;
  String? _selectedCategory;

  List<SkillModel> get skills => _skills;
  SkillStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _status == SkillStatus.loading;

  // Agrupar skills por categoria
  Map<String, List<SkillModel>> get skillsByCategory {
    final Map<String, List<SkillModel>> grouped = {};
    for (var skill in _skills) {
      final category = skill.category ?? 'Outras';
      if (!grouped.containsKey(category)) {
        grouped[category] = [];
      }
      grouped[category]!.add(skill);
    }
    return grouped;
  }

  // Obter categorias únicas
  List<String> get categories {
    return _skills
        .map((s) => s.category ?? 'Outras')
        .toSet()
        .toList()
      ..sort();
  }

  Future<void> loadSkills({String? category}) async {
    _status = SkillStatus.loading;
    _errorMessage = null;
    _selectedCategory = category;
    notifyListeners();

    try {
      _skills = await _apiService.getSkills(category: category);
      _status = SkillStatus.loaded;
    } catch (e) {
      _status = SkillStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> createSkill({
    required String name,
    required SkillLevel level,
    String? category,
  }) async {
    _status = SkillStatus.creating;
    _errorMessage = null;
    notifyListeners();

    try {
      final newSkill = await _apiService.createSkill(
        name: name,
        level: level,
        category: category,
      );
      
      _skills.add(newSkill);
      _sortSkills();
      _status = SkillStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = SkillStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSkill(String id, {String? name, SkillLevel? level, String? category}) async {
    _status = SkillStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _apiService.updateSkill(
        id,
        name: name,
        level: level,
        category: category,
      );
      
      final index = _skills.indexWhere((s) => s.id == id);
      if (index != -1) {
        _skills[index] = updated;
        _sortSkills();
      }
      
      _status = SkillStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = SkillStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSkill(String id) async {
    _status = SkillStatus.deleting;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteSkill(id);
      _skills.removeWhere((s) => s.id == id);
      _status = SkillStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = SkillStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> endorseSkill(String id) async {
    try {
      final updated = await _apiService.endorseSkill(id);
      final index = _skills.indexWhere((s) => s.id == id);
      if (index != -1) {
        _skills[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _sortSkills() {
    _skills.sort((a, b) {
      // Primeiro por nível (EXPERT > ADVANCED > INTERMEDIATE > BEGINNER)
      final levelOrder = {
        SkillLevel.expert: 4,
        SkillLevel.advanced: 3,
        SkillLevel.intermediate: 2,
        SkillLevel.beginner: 1,
      };
      final levelCompare = (levelOrder[b.level] ?? 0).compareTo(levelOrder[a.level] ?? 0);
      if (levelCompare != 0) return levelCompare;
      
      // Depois por nome
      return a.name.compareTo(b.name);
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
