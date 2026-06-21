import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseService — static access point for all Firebase instances.
///
///  Controllers and repositories import this instead of calling
///  FirebaseAuth.instance / FirebaseFirestore.instance directly.
///  Makes future testing easier (can be mocked at this boundary).
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseService {
  FirebaseService._();

  // ── Core instances ────────────────────────────────────────────────────────

  static FirebaseAuth      get auth    => FirebaseAuth.instance;
  static FirebaseFirestore get db      => FirebaseFirestore.instance;
  static FirebaseStorage   get storage => FirebaseStorage.instance;

  // ── Firestore collection references ──────────────────────────────────────

  /// users/{uid}  →  UserModel
  static CollectionReference<Map<String, dynamic>> get users =>
      db.collection('users');

  /// arenas/{arenaId}  →  ArenaModel  (courts embedded as array)
  static CollectionReference<Map<String, dynamic>> get arenas =>
      db.collection('arenas');

  /// bookings/{bookingId}  →  BookingModel
  static CollectionReference<Map<String, dynamic>> get bookings =>
      db.collection('bookings');

  /// featuredRequests/{requestId}  →  FeaturedRequestModel
  static CollectionReference<Map<String, dynamic>> get featuredRequests =>
      db.collection('featuredRequests');

  // ── Storage path helpers ──────────────────────────────────────────────────

  /// Payment screenshot: bookings/{bookingId}/payment.jpg
  static Reference paymentScreenshot(String bookingId) =>
      storage.ref('bookings/$bookingId/payment.jpg');

  /// Arena cover image: arenas/{arenaId}/cover.jpg
  static Reference arenaCover(String arenaId) =>
      storage.ref('arenas/$arenaId/cover.jpg');

  /// Featured request payment: featured/{requestId}/payment.jpg
  static Reference featuredPayment(String requestId) =>
      storage.ref('featured/$requestId/payment.jpg');

  // ── Timestamp helpers ─────────────────────────────────────────────────────

  static Timestamp toTimestamp(DateTime dt) => Timestamp.fromDate(dt);

  static DateTime fromTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String)    return DateTime.parse(value);
    return DateTime.now();
  }
}
