import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../utils/error_handler.dart';
import 'crash_reporting_service.dart';

/// Service class for handling Firebase Authentication operations
/// Provides methods for email/password auth, Google Sign-In, and session management
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get current authenticated user
  User? get currentUser => _auth.currentUser;

  /// Sign in with email and password
  /// Returns User object on success, null on failure
  Future<User?> signInWithEmail(String email, String password) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        final UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        
        // Record successful sign in
        CrashReportingService().recordMessage(
          'User signed in successfully',
          level: 'info',
          metadata: {'method': 'email', 'user_id': result.user?.uid},
        );
        
        return result.user;
      },
      context: 'AuthService.signInWithEmail',
      maxRetries: 1, // Don't retry auth failures
    );
  }

  /// Create new account with email and password
  /// Returns User object on success, null on failure
  Future<User?> createAccount(String email, String password) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        final UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        
        // Record successful account creation
        CrashReportingService().recordMessage(
          'Account created successfully',
          level: 'info',
          metadata: {'method': 'email', 'user_id': result.user?.uid},
        );
        
        return result.user;
      },
      context: 'AuthService.createAccount',
      maxRetries: 1, // Don't retry auth failures
    );
  }

  /// Sign in with Google account
  /// Returns User object on success, null on failure
  Future<User?> signInWithGoogle() async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        // Trigger the authentication flow
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        
        if (googleUser == null) {
          // User cancelled the sign-in
          CrashReportingService().recordMessage(
            'Google sign-in cancelled by user',
            level: 'info',
          );
          return null;
        }

        // Obtain the auth details from the request
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // Create a new credential
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Sign in to Firebase with the Google credential
        final UserCredential result = await _auth.signInWithCredential(credential);
        
        // Record successful sign in
        CrashReportingService().recordMessage(
          'User signed in with Google successfully',
          level: 'info',
          metadata: {'user_id': result.user?.uid},
        );
        
        return result.user;
      },
      context: 'AuthService.signInWithGoogle',
      maxRetries: 1, // Don't retry auth failures
    );
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      // Sign out from Google if signed in with Google
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
      
      // Sign out from Firebase
      await _auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
      rethrow;
    }
  }

  /// Delete the current user account
  /// This will permanently delete the user's Firebase Auth account
  Future<void> deleteAccount() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently signed in');
      }

      // Sign out from Google if signed in with Google
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      // Delete the user account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      debugPrint('Account deletion error: ${e.code} - ${e.message}');
      
      // Handle cases where re-authentication might be required
      if (e.code == 'requires-recent-login') {
        throw Exception('Please sign in again before deleting your account');
      }
      rethrow;
    } catch (e) {
      debugPrint('Unexpected account deletion error: $e');
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      debugPrint('Password reset error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected password reset error: $e');
      rethrow;
    }
  }

  /// Check if user is currently authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Get current user email
  String? get currentUserEmail => _auth.currentUser?.email;

  /// Re-authenticate user with password (required for sensitive operations)
  Future<void> reauthenticateWithPassword(String password) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null || user.email == null) {
        throw Exception('No user is currently signed in');
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      debugPrint('Re-authentication error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected re-authentication error: $e');
      rethrow;
    }
  }
}