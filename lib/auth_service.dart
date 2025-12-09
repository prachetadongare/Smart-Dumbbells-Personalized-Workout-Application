
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Optional re-login policy: force re-login after N days
  final int forceReloginDays = 30;

  /// Centralized Google Sign-In with retry logic on invalid/expired credential.
  /// If retryOnFailure==true, it will signOut and attempt a fresh sign-in once.
  Future<UserCredential> signInWithGoogle({bool retryOnFailure = false}) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(code: 'ERROR_ABORTED_BY_USER', message: 'Sign in aborted by user.');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      // If credentials are invalid/expired, optionally sign out and retry once.
      if (retryOnFailure && (e.code == 'invalid-credential' || e.code == 'account-exists-with-different-credential' || e.code == 'user-disabled' || e.code == 'ERROR_INVALID_CREDENTIAL')) {
        await safeSignOut();
        // try again once
        return await signInWithGoogle(retryOnFailure: false);
      }
      rethrow;
    }
  }

  /// Email/Password sign up
  Future<UserCredential> createUserWithEmail(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  /// Email/Password sign in
  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Send password reset email
  Future<void> sendPasswordReset(String email) async {
    return await _auth.sendPasswordResetEmail(email: email);
  }

  /// Sign out safely from Firebase and GoogleSignIn
  Future<void> safeSignOut() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await clearLoginTimestamp();
  }

  /// Save login time to SharedPreferences
  Future<void> saveLoginTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('loginTime', DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> clearLoginTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loginTime');
  }

  /// Check if re-login is required per policy
  Future<bool> shouldForceRelogin() async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt('loginTime');
    if (ts == null) return true;
    final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ts));
    return diff.inDays > forceReloginDays;
  }

  /// Turn firebase exceptions into user-friendly messages
  String userFriendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case "invalid-email":
        return "The email address is not valid.";
      case "user-disabled":
        return "This user has been disabled.";
      case "user-not-found":
        return "No user found for that email.";
      case "wrong-password":
        return "Wrong password provided.";
      case "account-exists-with-different-credential":
        return "Account exists with different credential. Please use the correct sign-in method.";
      case "invalid-credential":
        return "The credential is invalid or expired. Please sign in again.";
      case "ERROR_ABORTED_BY_USER":
      case "popup-closed-by-user":
        return "Sign in aborted by user.";
      default:
        return e.message ?? "Authentication error: ${e.code}";
    }
  }
}
