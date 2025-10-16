import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/error_handler.dart';
import '../services/crash_reporting_service.dart';

/// Provider class for managing authentication state throughout the app
/// Uses ChangeNotifier to notify widgets of authentication state changes
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  /// Current authenticated user
  User? get user => _user;
  
  /// Loading state for authentication operations
  bool get isLoading => _isLoading;
  
  /// Error message from last authentication operation
  String? get errorMessage => _errorMessage;
  
  /// Whether the provider has been initialized
  bool get isInitialized => _isInitialized;
  
  /// Whether user is currently authenticated
  bool get isAuthenticated => _user != null;
  
  /// Current user ID
  String? get currentUserId => _user?.uid;
  
  /// Current user email
  String? get currentUserEmail => _user?.email;
  
  /// Current user (alias for user getter)
  User? get currentUser => _user;

  AuthProvider() {
    _initializeAuthState();
  }

  /// Initialize authentication state and listen to auth changes
  void _initializeAuthState() {
    // Listen to authentication state changes
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      _isInitialized = true;
      notifyListeners();
    });
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Sign in with email and password
  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final User? user = await _authService.signInWithEmail(email, password);
      
      if (user != null) {
        _user = user;
        CrashReportingService().setUserId(user.uid);
        CrashReportingService().setUserEmail(user.email ?? '');
        _setLoading(false);
        return true;
      } else {
        _setError('Sign in failed. Please try again.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setLoading(false);
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      _setError(errorMessage);
      
      CrashReportingService().recordError(
        e,
        StackTrace.current,
        context: 'AuthProvider.signInWithEmail',
        metadata: {'email': email},
      );
      
      return false;
    }
  }

  /// Create new account with email and password
  Future<bool> createAccount(String email, String password) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final User? user = await _authService.createAccount(email, password);
      
      if (user != null) {
        _user = user;
        CrashReportingService().setUserId(user.uid);
        CrashReportingService().setUserEmail(user.email ?? '');
        _setLoading(false);
        return true;
      } else {
        _setError('Account creation failed. Please try again.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setLoading(false);
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      _setError(errorMessage);
      
      CrashReportingService().recordError(
        e,
        StackTrace.current,
        context: 'AuthProvider.createAccount',
        metadata: {'email': email},
      );
      
      return false;
    }
  }

  /// Sign in with Google account
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _setError(null);
      
      final User? user = await _authService.signInWithGoogle();
      
      if (user != null) {
        _user = user;
        _setLoading(false);
        return true;
      } else {
        // User cancelled the sign-in
        _setLoading(false);
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Google sign in failed. Please try again.');
      return false;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _authService.signOut();
      _user = null;
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Sign out failed. Please try again.');
    }
  }

  /// Delete current user account
  Future<bool> deleteAccount() async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _authService.deleteAccount();
      _user = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Account deletion failed. Please try again.');
      return false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to send password reset email. Please try again.');
      return false;
    }
  }

  /// Re-authenticate user with password
  Future<bool> reauthenticateWithPassword(String password) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _authService.reauthenticateWithPassword(password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Re-authentication failed. Please try again.');
      return false;
    }
  }

  /// Convert Firebase Auth error codes to user-friendly messages
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return e.message ?? 'An authentication error occurred. Please try again.';
    }
  }

  /// Initialize the provider (for state management integration)
  Future<void> initialize() async {
    // Already initialized in constructor, but this method is needed for integration
    if (!_isInitialized) {
      _initializeAuthState();
    }
  }

  /// Check authentication state (for state management integration)
  void checkAuthState() {
    // Force check current auth state
    final currentUser = FirebaseAuth.instance.currentUser;
    if (_user != currentUser) {
      _user = currentUser;
      notifyListeners();
    }
  }

  /// Reset the provider state (for state management integration)
  Future<void> reset() async {
    _user = null;
    _isLoading = false;
    _errorMessage = null;
    _isInitialized = false;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}