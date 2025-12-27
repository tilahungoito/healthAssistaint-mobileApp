import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:http_parser/http_parser.dart';
import '../config/app_config.dart';

class MalariaService {
  late final Dio _dio;

  MalariaService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.pythonServiceUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      headers: {
        'Accept': 'application/json',
      },
    ));

    // Configure for Android - allow all certificates and cleartext traffic
    if (Platform.isAndroid) {
      final adapter = IOHttpClientAdapter();
      adapter.createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => true;
        return client;
      };
      _dio.httpClientAdapter = adapter;
    }
  }

  Future<Map<String, dynamic>> predictMalaria(File imageFile) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist');
      }

      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'malaria_image.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      });

      print('[MalariaService] Sending request to: ${AppConfig.pythonPredictEndpoint}');
      print('[MalariaService] Image file size: ${await imageFile.length()} bytes');

      final response = await _dio.post(
        '/predict',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print('[MalariaService] Response status: ${response.statusCode}');
      print('[MalariaService] Response data: ${response.data}');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Malaria prediction failed: ${response.statusCode} - ${response.data}');
    } on DioException catch (e) {
      print('[MalariaService] DioException type: ${e.type}');
      print('[MalariaService] Error message: ${e.message}');
      print('[MalariaService] Error: ${e.error}');
      print('[MalariaService] Request path: ${e.requestOptions.path}');
      print('[MalariaService] Request baseUrl: ${e.requestOptions.baseUrl}');
      print('[MalariaService] Full URL: ${e.requestOptions.uri}');
      
      if (e.response != null) {
        print('[MalariaService] Response status: ${e.response?.statusCode}');
        print('[MalariaService] Response data: ${e.response?.data}');
      }
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout after 30 seconds.\n'
          'Service URL: ${AppConfig.pythonServiceUrl}\n'
          'Please check if the Python service is running and accessible from your device.'
        );
      } else if (e.type == DioExceptionType.connectionError) {
        final errorMsg = e.error?.toString() ?? e.message ?? 'Unknown connection error';
        throw Exception(
          'Cannot connect to Python service.\n'
          'Service URL: ${AppConfig.pythonServiceUrl}\n'
          'Error: $errorMsg\n\n'
          'Please ensure:\n'
          '1. Python service is running on port 5007\n'
          '2. Your phone and computer are on the same network\n'
          '3. Firewall allows connections on port 5007'
        );
      } else if (e.type == DioExceptionType.sendTimeout) {
        throw Exception(
          'Request timeout. The image file might be too large or network is slow.'
        );
      } else if (e.response != null) {
        throw Exception(
          'Server error: ${e.response?.statusCode}\n'
          'Response: ${e.response?.data}'
        );
      }
      throw Exception('Network error: ${e.message ?? e.error ?? "Unknown error"}');
    } catch (e, stackTrace) {
      print('[MalariaService] General error: $e');
      print('[MalariaService] Stack trace: $stackTrace');
      throw Exception('Malaria prediction error: $e');
    }
  }

  Future<bool> checkServiceHealth() async {
    try {
      print('[MalariaService] Checking health at: ${AppConfig.pythonServiceUrl}/health');
      print('[MalariaService] Full URL: ${AppConfig.pythonHealthEndpoint}');
      
      final response = await _dio.get(
        '/health',
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      print('[MalariaService] Health check response: ${response.statusCode}');
      print('[MalariaService] Health check data: ${response.data}');
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('[MalariaService] Health check DioException: ${e.type}');
      print('[MalariaService] Health check error: ${e.message}');
      print('[MalariaService] Health check error details: ${e.error}');
      if (e.response != null) {
        print('[MalariaService] Health check response status: ${e.response?.statusCode}');
        print('[MalariaService] Health check response data: ${e.response?.data}');
      }
      return false;
    } catch (e, stackTrace) {
      print('[MalariaService] Health check failed: $e');
      print('[MalariaService] Stack trace: $stackTrace');
      return false;
    }
  }
}

