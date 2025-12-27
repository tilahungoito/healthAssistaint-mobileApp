import '../models/user.dart';

/// Base interface for authentication services
/// Both AuthService and FirebaseAuthService implement this
abstract class AuthServiceBase {
  /// Get current session token
  String? get sessionToken;

  /// Sign in with email and password
  Future<User?> signIn(String email, String password);

  /// Sign up with email and password
  Future<User?> signUp(String email, String password, String? name);

  /// Sign in with Google
  Future<User?> signInWithGoogle();

  /// Get current session
  Future<SessionResponse?> getSession();

  /// Sign out
  Future<void> signOut();

  /// Clear session
  Future<void> clearSession();

  /// Get ID token for backend authentication (optional, for Firebase)
  Future<String?> getIdToken() async => null;
}

/// Session response model
class SessionResponse {
  final User user;
  final Map<String, dynamic> session;

  SessionResponse({required this.user, required this.session});

  /// Factory constructor for creating from JSON
  factory SessionResponse.fromJson(Map<String, dynamic> json) {
    return SessionResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      session: json['session'] as Map<String, dynamic>,
    );
  }
}

