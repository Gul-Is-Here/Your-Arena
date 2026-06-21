import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/core/services/firebase_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  UserModel — single model for all roles: customer | owner | admin
///
///  Firestore path: users/{uid}
///
///  Role is stored in Firestore and drives routing on login.
///  Admin accounts are created manually in Firebase Console — they cannot
///  be registered through the app.
/// ─────────────────────────────────────────────────────────────────────────────

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.role,
    required this.status,
    required this.createdAt,
    this.jazzcashNumber,
    this.accountTitle,
    this.fcmToken,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String city;

  /// 'customer' | 'owner' | 'admin'
  final String role;

  /// 'active' | 'suspended'
  final String status;

  final DateTime createdAt;

  // ── Owner-specific (null for customers / admins) ───────────────────────────
  final String? jazzcashNumber;
  final String? accountTitle;

  // ── Push notifications ────────────────────────────────────────────────────
  final String? fcmToken;

  // ── Computed ──────────────────────────────────────────────────────────────

  /// Two-letter initials derived from name (e.g. "Ali Hassan" → "AH").
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  bool get isOwner    => role == 'owner';
  bool get isCustomer => role == 'customer';
  bool get isAdmin    => role == 'admin';
  bool get isActive   => status == 'active';

  // ── Firestore serialisation ───────────────────────────────────────────────

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return UserModel(
      uid:            doc.id,
      name:           d['name']           as String? ?? '',
      email:          d['email']          as String? ?? '',
      phone:          d['phone']          as String? ?? '',
      city:           d['city']           as String? ?? '',
      role:           d['role']           as String? ?? 'customer',
      status:         d['status']         as String? ?? 'active',
      createdAt:      FirebaseService.fromTimestamp(d['createdAt']),
      jazzcashNumber: d['jazzcashNumber'] as String?,
      accountTitle:   d['accountTitle']   as String?,
      fcmToken:       d['fcmToken']       as String?,
    );
  }

  /// Use for creating/updating the Firestore document.
  Map<String, dynamic> toFirestore() => {
    'name':           name,
    'email':          email,
    'phone':          phone,
    'city':           city,
    'role':           role,
    'status':         status,
    'createdAt':      FirebaseService.toTimestamp(createdAt),
    if (jazzcashNumber != null) 'jazzcashNumber': jazzcashNumber,
    if (accountTitle   != null) 'accountTitle':   accountTitle,
    if (fcmToken       != null) 'fcmToken':        fcmToken,
  };

  // ── copyWith ──────────────────────────────────────────────────────────────

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    String? role,
    String? status,
    DateTime? createdAt,
    String? jazzcashNumber,
    String? accountTitle,
    String? fcmToken,
  }) =>
      UserModel(
        uid:            uid,
        name:           name           ?? this.name,
        email:          email          ?? this.email,
        phone:          phone          ?? this.phone,
        city:           city           ?? this.city,
        role:           role           ?? this.role,
        status:         status         ?? this.status,
        createdAt:      createdAt      ?? this.createdAt,
        jazzcashNumber: jazzcashNumber ?? this.jazzcashNumber,
        accountTitle:   accountTitle   ?? this.accountTitle,
        fcmToken:       fcmToken       ?? this.fcmToken,
      );

  @override
  String toString() => 'UserModel(uid: $uid, role: $role, name: $name)';
}
