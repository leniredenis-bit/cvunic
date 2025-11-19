/// API configuration constants
class ApiConstants {
  // Base URL - change to production URL when deploying
  static const String baseUrl = 'http://localhost:3000';
  
  // API Endpoints
  static const String apiPrefix = '/api';
  
  // Auth endpoints
  static const String authRegister = '$apiPrefix/auth/register';
  static const String authLogin = '$apiPrefix/auth/login';
  static const String authLogout = '$apiPrefix/auth/logout';
  static const String authMe = '$apiPrefix/auth/me';
  
  // User endpoints
  static const String userProfile = '$apiPrefix/users/profile';
  
  // Resume endpoints
  static String resumeBySlug(String slug) => '$apiPrefix/resume/$slug';
  static String resumeExport(String slug) => '$apiPrefix/resume/$slug/export';
  
  // Headers
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> authHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
}
