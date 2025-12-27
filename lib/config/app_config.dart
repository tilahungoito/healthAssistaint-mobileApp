import 'package:flutter/foundation.dart';

class AppConfig {
  // API Base URL - Update this to your backend URL.
  // Use emulator-friendly loopback so Android/iOS simulators can reach the host.
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // For Android emulator: use 10.0.2.2 to connect to host's localhost
        // For physical device: use your computer's IP address
        // Find your IP: ipconfig (Windows) - look for "Wireless LAN adapter" or "Ethernet adapter"
        // IMPORTANT: Make sure Next.js is running with -H 0.0.0.0 flag (already updated in package.json)
        return 'http://192.168.137.1:3000'; // Android emulator - use this for emulator
      // return 'http://192.168.43.121:3000'; // Physical device - uncomment and use your actual IP
      // return 'http://172.28.80.1:3000'; // If using WSL/Docker network
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:3000'; // iOS simulator loopback
      default:
        return 'http://localhost:3000';
    }
  }

  static String get pythonServiceUrl {
    if (kIsWeb) return 'http://localhost:5007';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // For Android: use the actual IP address where Python service is running
        return 'http://192.168.43.118:5007';
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:5007'; // iOS simulator loopback
      default:
        return 'http://localhost:5007';
    }
  }

  // API Endpoints
  static String get authBase => '$baseUrl/api/auth';
  static String get analyzeEndpoint => '$baseUrl/api/analyze';
  static String get healthHistoryEndpoint => '$baseUrl/api/health-history';
  static String get scanEndpoint => '$baseUrl/api/scan';
  static String get aiDoctorStartEndpoint => '$baseUrl/api/ai-doctor/start';
  static String get aiDoctorChatEndpoint => '$baseUrl/api/ai-doctor/chat';
  static String get aiDoctorEndEndpoint => '$baseUrl/api/ai-doctor/end';
  static String get aiDoctorReceiptEndpoint => '$baseUrl/api/ai-doctor/receipt';
  static String get malariaPredictEndpoint => '$baseUrl/api/malaria-predict';
  static String get pythonPredictEndpoint => '$pythonServiceUrl/predict';
  static String get pythonHealthEndpoint => '$pythonServiceUrl/health';

  // App Settings
  static const String appName = 'AI Health Assistant';
  static const String defaultLanguage = 'en';
  static const double defaultSearchRadius = 5.0; // km

  // Default location (fallback)
  static const double defaultLatitude = 40.7128;
  static const double defaultLongitude = -74.0060;

  // Better Auth endpoints
  static String get signInEndpoint => '$authBase/sign-in';
  static String get signUpEndpoint => '$authBase/sign-up';
  static String get signOutEndpoint => '$authBase/sign-out';
  static String get sessionEndpoint => '$authBase/session';
  static String get googleSignInEndpoint => '$authBase/sign-in/social';
}
