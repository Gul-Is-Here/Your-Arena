import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:your_arena/core/errors/app_exception.dart';
import 'package:your_arena/core/services/firebase_service.dart';
import 'package:your_arena/shared/models/user_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_auth_repository.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseAuthRepository — Phase 2 implementation of IAuthRepository.
///
///  Supports:
///    • Email + password sign-in / register
///    • Google Sign-In (all platforms)
///    • Apple Sign-In (iOS / macOS)
///    • Email verification on register
///    • Password reset
///    • Session persistence via authStateChanges stream
///
///  Admin accounts are login-only. Registration is blocked for role='admin'.
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseAuthRepository implements IAuthRepository {
  FirebaseAuthRepository();

  UserModel? _currentUser;

  @override
  UserModel? get currentUser => _currentUser;

  // ── Session stream ────────────────────────────────────────────────────────

  @override
  Stream<UserModel?> get authStateChanges {
    return FirebaseService.auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) {
        _currentUser = null;
        return null;
      }
      try {
        final doc = await FirebaseService.users
            .doc(fbUser.uid)
            .get() as DocumentSnapshot<Map<String, dynamic>>;
        if (!doc.exists) {
          _currentUser = null;
          return null;
        }
        _currentUser = UserModel.fromFirestore(doc);
        return _currentUser;
      } catch (_) {
        _currentUser = null;
        return null;
      }
    });
  }

  // ── Email + password ──────────────────────────────────────────────────────

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await FirebaseService.auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _fetchProfile(credential.user!.uid);
    } on FirebaseAuthException catch (e, st) {
      // ignore: avoid_print
      print('[signIn] FirebaseAuthException code=${e.code} msg=${e.message}\n$st');
      throw AppException.fromFirebaseAuth(e.code);
    } on AppException {
      rethrow;
    } catch (e, st) {
      // ignore: avoid_print
      print('[signIn] UNEXPECTED: $e\n$st');
      throw AppException(e.toString());
    }
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String city,
    required String role,
  }) async {
    if (role == 'admin') throw AppException.adminNotAllowed();

    try {
      final credential =
          await FirebaseService.auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user!;

      // Send verification before anything else
      await fbUser.sendEmailVerification();

      // Update display name on Auth record (best-effort)
      await fbUser.updateDisplayName(name.trim());

      final user = UserModel(
        uid: fbUser.uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        city: city,
        role: role,
        status: 'active',
        createdAt: DateTime.now(),
      );

      await FirebaseService.users.doc(fbUser.uid).set(user.toFirestore());
      _currentUser = user;
      return user;
    } on FirebaseAuthException catch (e, st) {
      // ignore: avoid_print
      print('[register] FirebaseAuthException code=${e.code} msg=${e.message}\n$st');
      throw AppException.fromFirebaseAuth(e.code);
    } on AppException {
      rethrow;
    } catch (e, st) {
      // ignore: avoid_print
      print('[register] UNEXPECTED: $e\n$st');
      throw AppException(e.toString());
    }
  }

  // ── Sign-out ──────────────────────────────────────────────────────────────

  @override
  Future<void> signOut() async {
    await Future.wait([
      FirebaseService.auth.signOut(),
      GoogleSignIn().signOut(),
    ]);
    _currentUser = null;
  }

  // ── Password reset ────────────────────────────────────────────────────────

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await FirebaseService.auth
          .sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppException.fromFirebaseAuth(e.code);
    }
  }

  // ── Email verification ────────────────────────────────────────────────────

  @override
  Future<void> sendEmailVerification() async {
    final user = FirebaseService.auth.currentUser;
    if (user == null) throw const AppException('Not signed in.');
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AppException.fromFirebaseAuth(e.code);
    }
  }

  @override
  Future<bool> refreshAndCheckEmailVerified() async {
    final user = FirebaseService.auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return FirebaseService.auth.currentUser?.emailVerified ?? false;
  }

  // ── FCM token ─────────────────────────────────────────────────────────────

  @override
  Future<void> updateFcmToken(String uid, String token) async {
    await FirebaseService.users.doc(uid).update({'fcmToken': token});
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw const AppException('Google sign-in was cancelled.');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential =
          await FirebaseService.auth.signInWithCredential(credential);

      final displayName = googleUser.displayName ??
          userCredential.user?.displayName ??
          '';
      return await _fetchOrCreateSocialUser(userCredential, displayName);
    } on FirebaseAuthException catch (e, st) {
      // ignore: avoid_print
      print('[signInWithGoogle] FirebaseAuthException code=${e.code} msg=${e.message}\n$st');
      throw AppException.fromFirebaseAuth(e.code);
    } on AppException {
      rethrow;
    } catch (e, st) {
      // ignore: avoid_print
      print('[signInWithGoogle] UNEXPECTED: $e\n$st');
      throw AppException(e.toString());
    }
  }

  // ── Apple Sign-In ─────────────────────────────────────────────────────────

  @override
  Future<UserModel> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      final userCredential =
          await FirebaseService.auth.signInWithCredential(oauthCredential);

      // Apple only provides name on first sign-in
      final displayName = [
        appleCredential.givenName,
        appleCredential.familyName,
      ].where((s) => s != null && s.isNotEmpty).join(' ');

      return await _fetchOrCreateSocialUser(userCredential, displayName);
    } on FirebaseAuthException catch (e, st) {
      // ignore: avoid_print
      print('[signInWithApple] FirebaseAuthException code=${e.code} msg=${e.message}\n$st');
      throw AppException.fromFirebaseAuth(e.code);
    } on AppException {
      rethrow;
    } catch (e, st) {
      // ignore: avoid_print
      print('[signInWithApple] UNEXPECTED: $e\n$st');
      throw AppException(e.toString());
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Fetch existing Firestore profile or create a new customer profile.
  Future<UserModel> _fetchOrCreateSocialUser(
    UserCredential cred,
    String displayName,
  ) async {
    final fbUser = cred.user!;
    final docRef = FirebaseService.users.doc(fbUser.uid)
        as DocumentReference<Map<String, dynamic>>;
    final doc = await docRef.get();

    if (doc.exists) {
      _currentUser = UserModel.fromFirestore(doc);
      return _currentUser!;
    }

    // First social sign-in — create customer profile
    final resolvedName = displayName.isNotEmpty
        ? displayName
        : (fbUser.displayName ?? 'User');

    final user = UserModel(
      uid: fbUser.uid,
      name: resolvedName,
      email: fbUser.email ?? '',
      phone: '',
      city: '',
      role: 'customer',
      status: 'active',
      createdAt: DateTime.now(),
    );
    await docRef.set(user.toFirestore());
    _currentUser = user;
    return user;
  }

  /// Fetch an existing Firestore user profile by UID.
  /// If the document doesn't exist (e.g. admin created via Firebase Console),
  /// auto-create it from Firebase Auth data with role='customer'.
  /// The admin must then set role='admin' manually in Firestore Console.
  Future<UserModel> _fetchProfile(String uid) async {
    final docRef = FirebaseService.users.doc(uid)
        as DocumentReference<Map<String, dynamic>>;
    final doc = await docRef.get();

    if (doc.exists) {
      _currentUser = UserModel.fromFirestore(doc);
      return _currentUser!;
    }

    // No Firestore document — this happens when an account is created via
    // Firebase Console (e.g. admin accounts). Auto-create from Auth data.
    // Role defaults to 'customer'; set role='admin' manually in Firestore Console.
    final fbUser = FirebaseService.auth.currentUser;
    if (fbUser == null) {
      throw const AppException('Session expired. Please log in again.');
    }

    final user = UserModel(
      uid: uid,
      name: fbUser.displayName ?? fbUser.email?.split('@').first ?? 'Admin',
      email: fbUser.email ?? '',
      phone: '',
      city: '',
      role: 'customer', // ← Set to 'admin' in Firestore Console after first login
      status: 'active',
      createdAt: DateTime.now(),
    );

    // Write the document — this will succeed because the user is writing their own doc
    await docRef.set(user.toFirestore());
    _currentUser = user;
    // ignore: avoid_print
    print('[_fetchProfile] Auto-created Firestore profile for $uid (role=customer). '
        'Set role="admin" in Firestore Console to grant admin access.');
    return user;
  }

  /// Generates a cryptographically secure random nonce string.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
        length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// SHA-256 hash a string — used as the Apple Sign-In nonce.
  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
