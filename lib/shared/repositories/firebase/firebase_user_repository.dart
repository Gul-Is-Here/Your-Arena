import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/core/services/firebase_service.dart';
import 'package:your_arena/shared/models/user_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_user_repository.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseUserRepository — Firestore user profile CRUD.
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseUserRepository implements IUserRepository {
  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<UserModel?> getUser(String uid) async {
    final doc = await FirebaseService.users.doc(uid).get()
        as DocumentSnapshot<Map<String, dynamic>>;
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<List<UserModel>> getUsersByRole(String role) async {
    // No orderBy — sort in Dart to avoid composite index requirement.
    final snap = await FirebaseService.users
        .where('role', isEqualTo: role)
        .get();
    final list = snap.docs
        .map((d) =>
            UserModel.fromFirestore(d as DocumentSnapshot<Map<String, dynamic>>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<UserModel>> getOwners() => getUsersByRole('owner');

  @override
  Future<List<UserModel>> getCustomers() => getUsersByRole('customer');

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<void> createUser(UserModel user) async {
    await FirebaseService.users.doc(user.uid).set(user.toFirestore());
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await FirebaseService.users.doc(user.uid).update(user.toFirestore());
  }

  @override
  Future<void> updateStatus(String uid, String status) async {
    await FirebaseService.users.doc(uid).update({'status': status});
  }
}
