import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service_base.dart';

class AuthProvider with ChangeNotifier {
  final AuthServiceBase _authService;
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isGuest = false;

  AuthProvider(this._authService) {
    _loadSession();
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isGuest => _isGuest;

  Future<void> _loadSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final session = await _authService.getSession();
      _user = session?.user;
      _isGuest = false;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signIn(email, password);
      _isGuest = false;
      _error = null;
      return _user != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp(String email, String password, String? name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signUp(email, password, name);
      _isGuest = false;
      _error = null;
      return _user != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signInWithGoogle();
      _isGuest = false;
      _error = null;
      return _user != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _isGuest = false;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Allows a lightweight guest session with no persisted history.
  Future<void> continueAsGuest() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.clearSession();
      _user = null;
      _isGuest = true;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Exit guest mode back to the auth screen.
  Future<void> exitGuest() async {
    _isGuest = false;
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

