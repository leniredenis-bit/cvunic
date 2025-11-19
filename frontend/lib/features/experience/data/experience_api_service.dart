import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/experience_model.dart';

class ExperienceApiService {
  final ApiClient _apiClient = ApiClient();

  Future<List<ExperienceModel>> getExperiences() async {
    try {
      final response = await _apiClient.client.get('/experiences');
      final List<dynamic> data = response.data['experiences'];
      return data.map((json) => ExperienceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao buscar experiências');
    }
  }

  Future<ExperienceModel> createExperience({
    required String position,
    required String company,
    String? location,
    required DateTime startDate,
    DateTime? endDate,
    bool isCurrent = false,
    String? description,
    List<String>? highlights,
  }) async {
    try {
      final response = await _apiClient.client.post('/experiences', data: {
        'position': position,
        'company': company,
        if (location != null) 'location': location,
        'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
        'isCurrent': isCurrent,
        if (description != null) 'description': description,
        if (highlights != null) 'highlights': highlights,
      });
      return ExperienceModel.fromJson(response.data['experience']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao criar experiência');
    }
  }

  Future<ExperienceModel> updateExperience(String id, {
    String? position,
    String? company,
    String? location,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    String? description,
    List<String>? highlights,
  }) async {
    try {
      final response = await _apiClient.client.put('/experiences/$id', data: {
        if (position != null) 'position': position,
        if (company != null) 'company': company,
        if (location != null) 'location': location,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
        if (isCurrent != null) 'isCurrent': isCurrent,
        if (description != null) 'description': description,
        if (highlights != null) 'highlights': highlights,
      });
      return ExperienceModel.fromJson(response.data['experience']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao atualizar experiência');
    }
  }

  Future<void> deleteExperience(String id) async {
    try {
      await _apiClient.client.delete('/experiences/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao deletar experiência');
    }
  }
}
