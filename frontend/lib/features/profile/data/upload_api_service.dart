import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UploadApiService {
  final String baseUrl = 'http://localhost:3000/api';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  /// Upload de foto de perfil
  Future<String> uploadProfilePhoto(File imageFile) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      
      if (token == null) {
        throw Exception('Usuário não autenticado');
      }

      final uri = Uri.parse('$baseUrl/upload/profile-photo');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers['Authorization'] = 'Bearer $token';
      
      // Adicionar arquivo
      final mimeType = _getMimeType(imageFile.path);
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          imageFile.path,
          contentType: MediaType.parse(mimeType),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['photoUrl'] as String;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Erro ao fazer upload da foto');
      }
    } catch (e) {
      throw Exception('Erro ao fazer upload: $e');
    }
  }

  /// Remover foto de perfil
  Future<void> deleteProfilePhoto() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      
      if (token == null) {
        throw Exception('Usuário não autenticado');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/upload/profile-photo'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Erro ao remover foto');
      }
    } catch (e) {
      throw Exception('Erro ao remover foto: $e');
    }
  }

  String _getMimeType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
