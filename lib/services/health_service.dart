import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/health_analysis.dart';
import '../services/auth_service_base.dart';

class HealthService {
  final Dio _dio = Dio();
  final AuthServiceBase _authService;

  HealthService(this._authService) {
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

  Future<HealthAnalysis> analyzeSymptoms({
    required String userInput,
    Map<String, dynamic>? additionalContext,
    String language = 'en',
  }) async {
    try {
      final headers = await _headers;
      print('[HealthService] Calling: ${AppConfig.analyzeEndpoint}');
      print('[HealthService] Headers: ${headers.keys.toList()}');
      
      final response = await _dio.post(
        AppConfig.analyzeEndpoint,
        data: {
          'userInput': userInput,
          if (additionalContext != null) 'additionalContext': additionalContext,
          'language': language,
        },
        options: Options(headers: headers),
      );

      print('[HealthService] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return HealthAnalysis.fromJson(response.data as Map<String, dynamic>);
      }
      
      // Try to extract analysis from error response if available
      if (response.statusCode == 500) {
        final errorData = response.data;
        if (errorData is Map && errorData.containsKey('analysis')) {
          print('[HealthService] Analysis found in error response, extracting...');
          return HealthAnalysis.fromJson(errorData['analysis'] as Map<String, dynamic>);
        }
      }
      
      throw Exception('Analysis failed: ${response.statusCode} - ${response.data}');
    } on DioException catch (e) {
      print('[HealthService] DioException: ${e.type}');
      print('[HealthService] Error: ${e.message}');
      print('[HealthService] Response: ${e.response?.data}');
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Is your Next.js backend running on ${AppConfig.baseUrl}?\n'
          'Make sure:\n'
          '1. Backend is running: cd health-assistant && npm run dev\n'
          '2. Backend URL is correct in app_config.dart\n'
          '3. Firewall is not blocking the connection'
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Cannot connect to backend at ${AppConfig.baseUrl}.\n'
          'Check if Next.js backend is running on port 3000.'
        );
      } else       if (e.response?.statusCode == 401) {
        throw Exception(
          'Authentication failed. Please sign in again.\n'
          'Error: ${e.response?.data}'
        );
      } else if (e.response?.statusCode == 500) {
        // Check if it's a database error
        final errorData = e.response?.data;
        if (errorData != null && errorData.toString().contains('Foreign key constraint')) {
          // Analysis succeeded but saving failed - this is not critical
          print('[HealthService] Analysis succeeded but failed to save record. Continuing...');
          // Still try to parse the response if it contains the analysis
          if (errorData is Map && errorData.containsKey('analysis')) {
            return HealthAnalysis.fromJson(errorData['analysis'] as Map<String, dynamic>);
          }
          // If we can't get the analysis from error, throw a user-friendly message
          throw Exception(
            'Analysis completed successfully, but there was an issue saving your record.\n'
            'Please try again or contact support if this persists.'
          );
        }
        throw Exception('Server error: ${e.response?.data}');
      }
      throw Exception('Health analysis error: ${e.message}');
    } catch (e) {
      print('[HealthService] General error: $e');
      throw Exception('Health analysis error: $e');
    }
  }

  Future<Map<String, dynamic>> analyzeBodyScan({
    required String scanDescription,
    required String scanType,
  }) async {
    try {
      final headers = await _headers;
      final response = await _dio.post(
        AppConfig.scanEndpoint,
        data: {
          'scanDescription': scanDescription,
          'scanType': scanType,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Scan analysis failed: ${response.data}');
    } catch (e) {
      throw Exception('Body scan error: $e');
    }
  }
}

