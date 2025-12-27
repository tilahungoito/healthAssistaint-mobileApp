import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user.dart';
import 'auth_service_base.dart';

/// Firebase Auth Service that maintains the same interface as the original AuthService
/// This allows you to swap implementations without changing providers
class FirebaseAuthService implements AuthServiceBase {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Get current session token (Firebase user ID)
  @override
  String? get sessionToken {
    return _auth.currentUser?.uid;
  }

  /// Get Firebase ID token for backend authentication
  @override
  Future<String?> getIdToken() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      return await user.getIdToken();
    } catch (e) {
      return null;
    }
  }

  /// Sign in with email and password
  @override
  Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return _firebaseUserToAppUser(credential.user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception('Sign in failed: ${e.message}');
    } catch (e) {
      throw Exception('Sign in error: $e');
    }
  }

  /// Sign up with email and password
  @override
  Future<User?> signUp(String email, String password, String? name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name if provided
      if (name != null && credential.user != null) {
        await credential.user!.updateDisplayName(name);
        await credential.user!.reload();
        final updatedUser = _auth.currentUser;
        return _firebaseUserToAppUser(updatedUser);
      }

      return _firebaseUserToAppUser(credential.user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception('Sign up failed: ${e.message}');
    } catch (e) {
      throw Exception('Sign up error: $e');
    }
  }

  /// Sign in with Google
  @override
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return _firebaseUserToAppUser(userCredential.user);
    } catch (e) {
      throw Exception('Google sign in error: $e');
    }
  }

  /// Get current session
  @override
  Future<SessionResponse?> getSession() async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return null;

      // Reload to get latest user data
      await firebaseUser.reload();
      final updatedUser = _auth.currentUser;

      if (updatedUser == null) return null;

      final appUser = _firebaseUserToAppUser(updatedUser);
      return SessionResponse(
        user: appUser!,
        session: {
          'uid': updatedUser.uid,
          'email': updatedUser.email,
          'emailVerified': updatedUser.emailVerified,
        },
      );
    } catch (e) {
      return null;
    }
  }

  /// Sign out
  @override
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      // Continue even if sign out fails
    }
  }

  /// Clear session (for guest mode)
  @override
  Future<void> clearSession() async {
    await signOut();
  }

  /// Convert Firebase User to App User model
  User? _firebaseUserToAppUser(firebase_auth.User? firebaseUser) {
    if (firebaseUser == null) return null;

    return User(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      emailVerified: firebaseUser.emailVerified,
      name: firebaseUser.displayName,
      image: firebaseUser.photoURL,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );
  }
}

// SessionResponse is now defined in auth_service_base.dart

