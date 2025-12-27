import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../services/auth_service_base.dart';
import 'health_history_service_base.dart';

class HealthHistoryService implements HealthHistoryServiceBase {
  final Dio _dio = Dio();
  final AuthServiceBase _authService;

  HealthHistoryService(this._authService) {
    _dio.options.baseUrl = AppConfig.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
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

  @override
  Future<HealthHistoryResponse> getHealthHistory() async {
    try {
      final headers = await _headers;
      final authToken = headers['Authorization']?.replaceAll('Bearer ', '');
      
      print('[HealthHistoryService] Fetching health history from: ${AppConfig.healthHistoryEndpoint}');
      print('[HealthHistoryService] Auth token present: ${authToken != null && authToken.isNotEmpty}');
      
      final response = await _dio.get(
        AppConfig.healthHistoryEndpoint,
        options: Options(headers: headers),
      );

      print('[HealthHistoryService] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        print('[HealthHistoryService] Successfully retrieved health history');
        return HealthHistoryResponse.fromJson(data);
      }
      
      print('[HealthHistoryService] Failed with status ${response.statusCode}: ${response.data}');
      throw Exception('Failed to fetch health history: ${response.data}');
    } on DioException catch (e) {
      print('[HealthHistoryService] DioException: ${e.type} - ${e.message}');
      if (e.response != null) {
        print('[HealthHistoryService] Response status: ${e.response?.statusCode}');
        print('[HealthHistoryService] Response data: ${e.response?.data}');
        
        if (e.response?.statusCode == 401) {
          throw Exception('Authentication failed. Please sign in again.');
        }
        if (e.response?.statusCode == 404) {
          throw Exception('Health history endpoint not found. Please check backend configuration.');
        }
      }
      
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Unable to connect to server. Please check your internet connection.');
      }
      
      throw Exception('Health history error: ${e.message ?? e.type}');
    } catch (e, stackTrace) {
      print('[HealthHistoryService] Error: $e');
      print('[HealthHistoryService] Stack trace: $stackTrace');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Health history error: $e');
    }
  }

  @override
  Future<void> deleteHealthRecord(String recordId) async {
    try {
      final headers = await _headers;
      final response = await _dio.delete(
        '${AppConfig.healthHistoryEndpoint}/$recordId',
        options: Options(headers: headers),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete record: ${response.data}');
      }
    } catch (e) {
      throw Exception('Delete record error: $e');
    }
  }

  @override
  Future<void> bulkDeleteHealthRecords(List<String> recordIds) async {
    try {
      final headers = await _headers;
      final response = await _dio.post(
        '${AppConfig.healthHistoryEndpoint}/bulk-delete',
        data: {'ids': recordIds},
        options: Options(headers: headers),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete records: ${response.data}');
      }
    } catch (e) {
      throw Exception('Bulk delete error: $e');
    }
  }
}

// HealthHistoryResponse is now defined in health_history_service_base.dart

