import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/education_model.dart';

class EducationApiService {
  final ApiClient _apiClient = ApiClient();

  Future<List<EducationModel>> getEducation() async {
    try {
      final response = await _apiClient.client.get('/education');
      final List<dynamic> data = response.data['education'];
      return data.map((json) => EducationModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao buscar educação');
    }
  }

  Future<EducationModel> createEducation({
    required String institution,
    required String area,
    required String studyType,
    required DateTime startDate,
    DateTime? endDate,
    bool isCurrent = false,
    String? grade,
    List<String>? courses,
  }) async {
    try {
      final response = await _apiClient.client.post('/education', data: {
        'institution': institution,
        'area': area,
        'studyType': studyType,
        'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
        'isCurrent': isCurrent,
        if (grade != null) 'grade': grade,
        if (courses != null) 'courses': courses,
      });
      return EducationModel.fromJson(response.data['education']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao criar formação');
    }
  }

  Future<EducationModel> updateEducation(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.client.put('/education/$id', data: data);
      return EducationModel.fromJson(response.data['education']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao atualizar formação');
    }
  }

  Future<void> deleteEducation(String id) async {
    try {
      await _apiClient.client.delete('/education/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Erro ao deletar formação');
    }
  }
}
