import 'package:dio/dio.dart';
import 'models/resume_response.dart';

class ResumeApiService {
  final Dio _dio;
  final String baseUrl;

  ResumeApiService({
    required Dio dio,
    required this.baseUrl,
  }) : _dio = dio;

  /// Obter currículo público por slug
  Future<ResumeResponse> getResumeBySlug(String slug) async {
    try {
      final response = await _dio.get('$baseUrl/cv/$slug');

      if (response.statusCode == 200) {
        return ResumeResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to load resume',
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('Currículo não encontrado');
      }
      throw Exception('Erro ao carregar currículo: ${e.message}');
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }

  /// Obter preview do currículo (requer autenticação)
  Future<ResumeResponse> getResumePreview(String userId) async {
    try {
      final response = await _dio.get(
        '$baseUrl/cv/preview/$userId',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_dio.options.headers['Authorization']}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return ResumeResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to load resume preview',
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Autenticação necessária');
      }
      if (e.response?.statusCode == 404) {
        throw Exception('Currículo não encontrado');
      }
      throw Exception('Erro ao carregar preview: ${e.message}');
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }

  /// Exportar currículo como PDF
  Future<String> exportResumePdf(String slug) async {
    try {
      final response = await _dio.get(
        '$baseUrl/cv/$slug/pdf',
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200) {
        // Retorna os bytes do PDF para serem salvos
        return response.data.toString();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to export PDF',
        );
      }
    } on DioException catch (e) {
      throw Exception('Erro ao exportar PDF: ${e.message}');
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }
}
