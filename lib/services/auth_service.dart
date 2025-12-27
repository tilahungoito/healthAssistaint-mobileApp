import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/app_config.dart';
import '../models/user.dart';
import 'auth_service_base.dart';

class AuthService implements AuthServiceBase {
  final Dio _dio = Dio();
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  SharedPreferences? _prefs;

  AuthService() {
    _dio.options.baseUrl = AppConfig.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }

  @override
  String? get sessionToken {
    return _prefs?.getString('session_token');
  }

  Future<void> _saveSessionToken(String token) async {
    await _prefs?.setString('session_token', token);
  }

  Future<void> _clearSessionToken() async {
    await _prefs?.remove('session_token');
  }

  Map<String, String> get _headers {
    final token = sessionToken;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Cookie': 'better-auth.session_token=$token',
    };
  }

  void _logDioError(dynamic e) {
    if (e is DioException) {
      // ignore: avoid_print
      print(
          'Dio error: type=${e.type} status=${e.response?.statusCode} data=${e.response?.data}');
    } else {
      // ignore: avoid_print
      print('Non-Dio error: $e');
    }
  }

  @override
  Future<User?> signIn(String email, String password) async {
    try {
      final response = await _dio.post(
        AppConfig.signInEndpoint,
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          headers: _headers,
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 302) {
        // Extract session token from Set-Cookie header
        final cookies = response.headers['set-cookie'];
        if (cookies != null && cookies.isNotEmpty) {
          final cookieString = cookies.first;
          final tokenMatch = RegExp(r'better-auth\.session_token=([^;]+)')
              .firstMatch(cookieString);
          if (tokenMatch != null) {
            await _saveSessionToken(tokenMatch.group(1)!);
          }
        }

        // Get session to get user info
        final session = await getSession();
        return session?.user;
      }
      throw Exception('Sign in failed: ${response.data}');
    } catch (e) {
      _logDioError(e);
      throw Exception('Sign in error: $e');
    }
  }

  @override
  Future<User?> signUp(String email, String password, String? name) async {
    try {
      final response = await _dio.post(
        AppConfig.signUpEndpoint,
        data: {
          'email': email,
          'password': password,
          if (name != null) 'name': name,
        },
        options: Options(
          headers: _headers,
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 302) {
        final cookies = response.headers['set-cookie'];
        if (cookies != null && cookies.isNotEmpty) {
          final cookieString = cookies.first;
          final tokenMatch = RegExp(r'better-auth\.session_token=([^;]+)')
              .firstMatch(cookieString);
          if (tokenMatch != null) {
            await _saveSessionToken(tokenMatch.group(1)!);
          }
        }

        final session = await getSession();
        return session?.user;
      }
      throw Exception('Sign up failed: ${response.data}');
    } catch (e) {
      _logDioError(e);
      throw Exception('Sign up error: $e');
    }
  }

  @override
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final response = await _dio.post(
        '${AppConfig.authBase}/sign-in/social',
        data: {
          'provider': 'google',
          'providerId': 'google',
          'redirectURI': '${AppConfig.baseUrl}/api/auth/callback/google',
        },
        queryParameters: {
          'code': googleAuth.idToken,
        },
        options: Options(
          headers: _headers,
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );

      // Log server response to help debug connectivity/auth issues on device.
      // Remove once verified working.
      // ignore: avoid_print
      print(
          'Google sign-in response status=${response.statusCode} data=${response.data}');

      if (response.statusCode == 200 || response.statusCode == 302) {
        final cookies = response.headers['set-cookie'];
        if (cookies != null && cookies.isNotEmpty) {
          final cookieString = cookies.first;
          final tokenMatch = RegExp(r'better-auth\.session_token=([^;]+)')
              .firstMatch(cookieString);
          if (tokenMatch != null) {
            await _saveSessionToken(tokenMatch.group(1)!);
          }
        }

        final session = await getSession();
        return session?.user;
      }
      throw Exception('Google sign in failed: ${response.data}');
    } catch (e) {
      _logDioError(e);
      throw Exception('Google sign in error: $e');
    }
  }

  @override
  Future<SessionResponse?> getSession() async {
    try {
      final response = await _dio.get(
        AppConfig.sessionEndpoint,
        options: Options(
          headers: _headers,
        ),
      );

      if (response.statusCode == 200) {
        return SessionResponse.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _dio.post(
        AppConfig.signOutEndpoint,
        options: Options(headers: _headers),
      );
    } catch (e) {
      // Continue even if API call fails
    } finally {
      await _clearSessionToken();
      await _googleSignIn.signOut();
    }
  }

  /// Clears local auth state without making a network request.
  @override
  Future<void> clearSession() async {
    await _clearSessionToken();
    await _googleSignIn.signOut();
  }

  /// Get ID token (not used for old API, returns null)
  @override
  Future<String?> getIdToken() async => null;
}

// SessionResponse is now defined in auth_service_base.dart

