import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../services/auth_service_base.dart';

class AIDoctorService {
  final Dio _dio = Dio();
  final AuthServiceBase _authService;

  AIDoctorService(this._authService) {
    _dio.options.baseUrl = AppConfig.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 60);
    _dio.options.receiveTimeout = const Duration(seconds: 60);
  }

  Future<Map<String, String>> get _headers async {
    // Try to get Firebase ID token for backend authentication
    String? authToken = await _authService.getIdToken();
    
    // Fallback to session token if no ID token
    authToken ??= _authService.sessionToken;
    
    return {
      'Content-Type': 'application/json',
      if (authToken != null) 'Authorization': 'Bearer $authToken',
    };
  }

  Future<Map<String, dynamic>> startConsultation({
    String language = 'en',
  }) async {
    try {
      final headers = await _headers;
      print('[AIDoctorService] Calling: ${AppConfig.aiDoctorStartEndpoint}');
      print('[AIDoctorService] Headers: ${headers.keys.toList()}');
      
      final response = await _dio.post(
        AppConfig.aiDoctorStartEndpoint,
        data: {'language': language},
        options: Options(headers: headers),
      );

      print('[AIDoctorService] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to start consultation: ${response.statusCode} - ${response.data}');
    } on DioException catch (e) {
      print('[AIDoctorService] DioException: ${e.type}');
      print('[AIDoctorService] Error: ${e.message}');
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Is your Next.js backend running on ${AppConfig.baseUrl}?'
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Cannot connect to backend at ${AppConfig.baseUrl}.\n'
          'Check if Next.js backend is running on port 3000.'
        );
      } else if (e.response?.statusCode == 401) {
        throw Exception(
          'Authentication failed. Please sign in again.'
        );
      }
      throw Exception('Start consultation error: ${e.message}');
    } catch (e) {
      print('[AIDoctorService] General error: $e');
      throw Exception('Start consultation error: $e');
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String sessionId,
    required String message,
    String language = 'en',
  }) async {
    try {
      final headers = await _headers;
      final response = await _dio.post(
        AppConfig.aiDoctorChatEndpoint,
        data: {
          'sessionId': sessionId,
          'message': message,
          'language': language,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to send message: ${response.data}');
    } catch (e) {
      throw Exception('Send message error: $e');
    }
  }

  Future<Map<String, dynamic>> endConsultation({
    required String sessionId,
  }) async {
    try {
      final headers = await _headers;
      final response = await _dio.post(
        AppConfig.aiDoctorEndEndpoint,
        data: {'sessionId': sessionId},
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to end consultation: ${response.data}');
    } catch (e) {
      throw Exception('End consultation error: $e');
    }
  }

  Future<Map<String, dynamic>> getReceipt({
    required String sessionId,
  }) async {
    try {
      final headers = await _headers;
      final response = await _dio.get(
        '${AppConfig.aiDoctorReceiptEndpoint}?sessionId=$sessionId',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to get receipt: ${response.data}');
    } catch (e) {
      throw Exception('Get receipt error: $e');
    }
  }
}

