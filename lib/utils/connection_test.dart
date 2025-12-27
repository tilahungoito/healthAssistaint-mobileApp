import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../services/auth_service_base.dart';

/// Utility to test backend connectivity
class ConnectionTest {
  final AuthServiceBase _authService;
  final Dio _dio = Dio();

  ConnectionTest(this._authService) {
    _dio.options.baseUrl = AppConfig.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<Map<String, dynamic>> testConnection() async {
    final results = <String, dynamic>{
      'baseUrl': AppConfig.baseUrl,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Test 1: Basic connectivity
    try {
      final response = await _dio.get(
        '${AppConfig.baseUrl}/api/health',
        options: Options(
          validateStatus: (status) => status! < 600,
        ),
      );
      results['basicConnectivity'] = {
        'success': true,
        'statusCode': response.statusCode,
        'message': 'Backend is reachable',
      };
    } catch (e) {
      results['basicConnectivity'] = {
        'success': false,
        'error': e.toString(),
        'message': 'Cannot reach backend. Is it running on port 3000?',
      };
    }

    // Test 2: Firebase token
    try {
      final token = await _authService.getIdToken();
      results['firebaseToken'] = {
        'success': token != null,
        'hasToken': token != null,
        'tokenLength': token?.length ?? 0,
        'message': token != null
            ? 'Firebase token available'
            : 'No Firebase token (user not signed in)',
      };
    } catch (e) {
      results['firebaseToken'] = {
        'success': false,
        'error': e.toString(),
        'message': 'Error getting Firebase token',
      };
    }

    // Test 3: Analyze endpoint
    try {
      final token = await _authService.getIdToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await _dio.post(
        AppConfig.analyzeEndpoint,
        data: {
          'userInput': 'test',
          'language': 'en',
        },
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 600,
        ),
      );

      results['analyzeEndpoint'] = {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'message': response.statusCode == 200
            ? 'Analyze endpoint works'
            : 'Analyze endpoint returned error: ${response.statusCode}',
      };
    } catch (e) {
      results['analyzeEndpoint'] = {
        'success': false,
        'error': e.toString(),
        'message': 'Cannot connect to analyze endpoint',
      };
    }

    // Test 4: AI Doctor endpoint
    try {
      final token = await _authService.getIdToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await _dio.post(
        AppConfig.aiDoctorStartEndpoint,
        data: {'language': 'en'},
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 600,
        ),
      );

      results['aiDoctorEndpoint'] = {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'message': response.statusCode == 200
            ? 'AI Doctor endpoint works'
            : 'AI Doctor endpoint returned error: ${response.statusCode}',
      };
    } catch (e) {
      results['aiDoctorEndpoint'] = {
        'success': false,
        'error': e.toString(),
        'message': 'Cannot connect to AI Doctor endpoint',
      };
    }

    return results;
  }

  String formatResults(Map<String, dynamic> results) {
    final buffer = StringBuffer();
    buffer.writeln('=== Connection Test Results ===');
    buffer.writeln('Backend URL: ${results['baseUrl']}');
    buffer.writeln('Time: ${results['timestamp']}');
    buffer.writeln('');

    // Basic connectivity
    final basic = results['basicConnectivity'] as Map<String, dynamic>;
    buffer.writeln('1. Basic Connectivity:');
    buffer.writeln('   ${basic['success'] ? '✅' : '❌'} ${basic['message']}');
    if (!basic['success']) {
      buffer.writeln('   Error: ${basic['error']}');
    }
    buffer.writeln('');

    // Firebase token
    final token = results['firebaseToken'] as Map<String, dynamic>;
    buffer.writeln('2. Firebase Token:');
    buffer.writeln('   ${token['success'] ? '✅' : '⚠️'} ${token['message']}');
    buffer.writeln('');

    // Analyze endpoint
    final analyze = results['analyzeEndpoint'] as Map<String, dynamic>;
    buffer.writeln('3. Analyze Endpoint:');
    buffer.writeln('   ${analyze['success'] ? '✅' : '❌'} ${analyze['message']}');
    if (!analyze['success']) {
      buffer.writeln('   Error: ${analyze['error']}');
    }
    buffer.writeln('');

    // AI Doctor endpoint
    final aiDoctor = results['aiDoctorEndpoint'] as Map<String, dynamic>;
    buffer.writeln('4. AI Doctor Endpoint:');
    buffer.writeln('   ${aiDoctor['success'] ? '✅' : '❌'} ${aiDoctor['message']}');
    if (!aiDoctor['success']) {
      buffer.writeln('   Error: ${aiDoctor['error']}');
    }

    return buffer.toString();
  }
}

