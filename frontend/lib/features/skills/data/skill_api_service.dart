import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/skill_model.dart';

class SkillApiService {
  final ApiClient _apiClient = ApiClient();

  Future<List<SkillModel>> getSkills({String? category}) async {
    try {
      final response = await _apiClient.client.get(
        '/skills',
        queryParameters: category != null ? {'category': category} : null,
      );
      final List<dynamic> data = response.data['skills'];
      return data.map((json) => SkillModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao buscar habilidades');
    }
  }

  Future<SkillModel> createSkill({
    required String name,
    required SkillLevel level,
    String? category,
  }) async {
    try {
      final response = await _apiClient.client.post('/skills', data: {
        'name': name,
        'level': level.name.toUpperCase(),
        if (category != null) 'category': category,
      });
      return SkillModel.fromJson(response.data['skill']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao criar habilidade');
    }
  }

  Future<SkillModel> updateSkill(String id, {String? name, SkillLevel? level, String? category}) async {
    try {
      final response = await _apiClient.client.put('/skills/$id', data: {
        if (name != null) 'name': name,
        if (level != null) 'level': level.name.toUpperCase(),
        if (category != null) 'category': category,
      });
      return SkillModel.fromJson(response.data['skill']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao atualizar habilidade');
    }
  }

  Future<void> deleteSkill(String id) async {
    try {
      await _apiClient.client.delete('/skills/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao deletar habilidade');
    }
  }

  Future<SkillModel> endorseSkill(String id) async {
    try {
      final response = await _apiClient.client.post('/skills/$id/endorse');
      return SkillModel.fromJson(response.data['skill']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao adicionar endorsement');
    }
  }
}
