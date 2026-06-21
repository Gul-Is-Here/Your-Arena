import 'package:your_arena/shared/models/user_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  IAuthRepository — contract for authentication operations.
///
///  Firebase implementation: lib/shared/repositories/firebase/firebase_auth_repository.dart
///
///  Rules:
///  - Only 'customer' and 'owner' roles can be registered through the app.
///  - 'admin' accounts are created manually in Firebase Console.
///  - After sign-in the repository reads the user's Firestore doc to get role.
/// ─────────────────────────────────────────────────────────────────────────────

abstract class IAuthRepository {
  // ── Session ───────────────────────────────────────────────────────────────

  /// Emits the currently signed-in [UserModel], or null on sign-out.
  /// Used by SplashScreen to persist sessions across app restarts.
  Stream<UserModel?> get authStateChanges;

  /// Currently authenticated user, or null.
  UserModel? get currentUser;

  // ── Auth actions ──────────────────────────────────────────────────────────

  /// Sign in with email + password.
  /// Reads Firestore users/{uid} to populate role and profile.
  /// Throws [AppException] on failure.
  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  /// Create a new account for [role] = 'customer' | 'owner' only.
  /// Creates FirebaseAuth user + writes users/{uid} to Firestore.
  /// Throws [AppException.adminNotAllowed] if role == 'admin'.
  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String city,
    required String role,
  });

  /// Sign out the current user.
  Future<void> signOut();

  /// Send a password-reset email.
  Future<void> sendPasswordReset(String email);

  /// Send (or resend) the email verification link.
  Future<void> sendEmailVerification();

  /// Reload the Firebase user token and return whether the email is verified.
  Future<bool> refreshAndCheckEmailVerified();

  /// Update the user's FCM token in Firestore after obtaining it from FCM.
  Future<void> updateFcmToken(String uid, String token);

  // ── Social sign-in ────────────────────────────────────────────────────────

  /// Sign in (or register) with Google.
  /// Creates a Firestore user doc with role='customer' on first sign-in.
  /// Throws [AppException] on failure or cancellation.
  Future<UserModel> signInWithGoogle();

  /// Sign in (or register) with Apple ID — iOS/macOS only.
  /// Creates a Firestore user doc with role='customer' on first sign-in.
  /// Throws [AppException] on failure or cancellation.
  Future<UserModel> signInWithApple();
}
