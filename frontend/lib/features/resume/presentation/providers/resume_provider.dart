import 'package:flutter/foundation.dart';
import '../../data/resume_api_service.dart';
import '../../data/models/resume_response.dart';

class ResumeProvider extends ChangeNotifier {
  final ResumeApiService _apiService;

  ResumeProvider({required ResumeApiService apiService})
      : _apiService = apiService;

  bool _isLoading = false;
  String? _error;
  ResumeResponse? _resumeData;

  bool get isLoading => _isLoading;
  String? get error => _error;
  ResumeResponse? get resumeData => _resumeData;

  /// Carregar currículo por slug
  Future<void> loadResumeBySlug(String slug) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resumeData = await _apiService.getResumeBySlug(slug);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _resumeData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carregar preview do currículo (autenticado)
  Future<void> loadResumePreview(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resumeData = await _apiService.getResumePreview(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _resumeData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Compartilhar currículo
  Future<void> shareResume(String slug, String baseUrl) async {
    try {
      final shareUrl = '$baseUrl/resume/$slug';
      final text = _resumeData != null
          ? 'Confira o currículo de ${_resumeData!.profile.name}: $shareUrl'
          : 'Confira este currículo: $shareUrl';

      // TODO: Implementar share quando adicionar package share_plus
      // await Share.share(
      //   text,
      //   subject: 'Currículo - ${_resumeData?.profile.name ?? slug}',
      // );
      
      print('Share URL: $text');
    } catch (e) {
      _error = 'Erro ao compartilhar: $e';
      notifyListeners();
    }
  }

  /// Exportar currículo como PDF
  Future<void> exportPdf(String slug) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.exportResumePdf(slug);
      // O PDF será baixado automaticamente
      _error = null;
    } catch (e) {
      _error = 'Erro ao exportar PDF: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Resetar estado
  void resetState() {
    _isLoading = false;
    _error = null;
    _resumeData = null;
    notifyListeners();
  }

  /// Limpar apenas o erro
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
