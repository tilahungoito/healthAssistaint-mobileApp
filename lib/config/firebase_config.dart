/// Configuration for Firebase usage
/// Set USE_FIREBASE to true to use Firebase services, false to use original API services
class FirebaseConfig {
  /// Set to true to use Firebase Auth and Firestore
  /// Set to false to use the original API-based services
  static const bool USE_FIREBASE = false; // Change to true to enable Firebase

  /// Firebase project configuration
  /// These will be automatically loaded from google-services.json (Android) 
  /// and GoogleService-Info.plist (iOS)
  /// For web, configure in web/index.html
}






