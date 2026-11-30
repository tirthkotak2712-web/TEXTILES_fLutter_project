import 'package:firebase_auth/firebase_auth.dart';

/// Wraps Firebase Authentication for email/password sign-in.
class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;

  /// Stream of auth state changes (null = signed out).
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Current signed-in user (null if not signed in).
  static User? get currentUser => _auth.currentUser;

  /// Sign in with [email] and [password].
  /// Throws [FirebaseAuthException] on failure.
  static Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  /// Register a new user with [email], [password], and optional [displayName].
  static Future<UserCredential> signUp(
    String email,
    String password, {
    String? displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (displayName != null && displayName.isNotEmpty) {
      await cred.user?.updateDisplayName(displayName);
    }
    return cred;
  }

  /// Sign out the current user.
  static Future<void> signOut() => _auth.signOut();

  /// Send a password-reset email to [email].
  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Change password for the currently signed-in user.
  static Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) throw Exception('Not signed in');
    // Re-authenticate before changing password.
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  /// Update display name of the currently signed-in user.
  static Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }

  /// Returns a human-readable message for common Firebase Auth errors.
  static String friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Authentication error. Please try again.';
    }
  }
}
