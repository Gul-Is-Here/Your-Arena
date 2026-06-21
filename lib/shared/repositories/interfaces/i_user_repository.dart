import 'package:your_arena/shared/models/user_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  IUserRepository — Firestore user profile CRUD.
///
///  Firebase implementation: lib/shared/repositories/firebase/firebase_user_repository.dart
///
///  Note: authentication (sign-in/register) lives in IAuthRepository.
///  This repository handles profile reads/writes only.
/// ─────────────────────────────────────────────────────────────────────────────

abstract class IUserRepository {
  // ── Read ──────────────────────────────────────────────────────────────────

  /// Fetch a single user by UID. Returns null if not found.
  Future<UserModel?> getUser(String uid);

  /// Fetch all users with a given role ('customer' | 'owner' | 'admin').
  Future<List<UserModel>> getUsersByRole(String role);

  /// Convenience wrappers.
  Future<List<UserModel>> getOwners();
  Future<List<UserModel>> getCustomers();

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Create or overwrite the Firestore document for a new user.
  Future<void> createUser(UserModel user);

  /// Merge-update selected fields (name, phone, city, etc.).
  Future<void> updateUser(UserModel user);

  /// Suspend or reactivate a user account.
  Future<void> updateStatus(String uid, String status);
}
