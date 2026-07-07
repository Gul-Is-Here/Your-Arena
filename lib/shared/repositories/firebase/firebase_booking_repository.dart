import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/shared/models/booking_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_booking_repository.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseBookingRepository
///
///  Firestore collection: bookings/{bookingId}
///
///  Indexes required (Firestore Console → Indexes → Composite):
///    1. customerId ASC + createdAt DESC
///    2. ownerId    ASC + createdAt DESC
///    3. arenaId    ASC + date       ASC   (for slot availability)
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseBookingRepository implements IBookingRepository {
  FirebaseBookingRepository()
      : _col = FirebaseFirestore.instance.collection('bookings');

  final CollectionReference<Map<String, dynamic>> _col;

  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<List<BookingModel>> getBookingsByCustomer(String customerId) async {
    final snap = await _col
        .where('customerId', isEqualTo: customerId)
        .get();
    final list = snap.docs
        .map((d) => BookingModel.fromFirestore(d))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<BookingModel>> getBookingsByOwner(String ownerId) async {
    final snap = await _col
        .where('ownerId', isEqualTo: ownerId)
        .get();
    final list = snap.docs
        .map((d) => BookingModel.fromFirestore(d))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<BookingModel>> getAllBookings({String? status}) async {
    Query<Map<String, dynamic>> q = _col;
    if (status != null) q = q.where('status', isEqualTo: status);
    final snap = await q.get();
    final list = snap.docs
        .map((d) => BookingModel.fromFirestore(d))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<BookingModel?> getBooking(String bookingId) async {
    final doc = await _col.doc(bookingId).get();
    if (!doc.exists || doc.data() == null) return null;
    return BookingModel.fromFirestore(doc);
  }

  @override
  Stream<List<BookingModel>> streamBookingsByOwner(String ownerId) =>
      _col
          .where('ownerId', isEqualTo: ownerId)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => BookingModel.fromFirestore(d))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Stream<List<BookingModel>> streamBookingsByCustomer(String customerId) =>
      _col
          .where('customerId', isEqualTo: customerId)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => BookingModel.fromFirestore(d))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<String> createBooking(BookingModel booking) async {
    final ref = await _col.add(booking.toFirestore());
    return ref.id;
  }

  @override
  Future<void> updateBookingStatus(
    String bookingId,
    String status, {
    String? ownerNote,
    String? paymentScreenshotUrl,
    bool? isCheckedIn,
  }) async {
    final data = <String, dynamic>{'status': status};
    if (ownerNote            != null) data['ownerNote']            = ownerNote;
    if (paymentScreenshotUrl != null) data['paymentScreenshotUrl'] = paymentScreenshotUrl;
    if (isCheckedIn          != null) data['isCheckedIn']          = isCheckedIn;
    await _col.doc(bookingId).update(data);
  }

  // ── Slot availability (not in IBookingRepository — bonus helper) ──────────

  /// Returns the set of booked hours for [courtIds] on [date] at [arenaId].
  /// A slot is booked if any active booking overlaps it on any selected court.
  ///
  /// Uses a single-field equality filter on arenaId (no composite index needed).
  /// Date filtering is done in Dart to avoid the index requirement.
  Future<Set<int>> getBookedSlotHours({
    required String arenaId,
    required List<String> courtIds,
    required DateTime date,
  }) async {
    // Single equality filter — no composite index required.
    final snap = await _col
        .where('arenaId', isEqualTo: arenaId)
        .get();

    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd   = dayStart.add(const Duration(days: 1));

    final hours = <int>{};
    for (final doc in snap.docs) {
      final b = BookingModel.fromFirestore(doc);

      // Skip cancelled/rejected
      if (b.status == 'cancelled' || b.status == 'rejected') continue;

      // Filter to the requested date in Dart
      if (b.date.isBefore(dayStart) || !b.date.isBefore(dayEnd)) continue;

      // Skip if no court overlap with the courts the customer selected
      final bookedCourtIds = b.courts.map((c) => c.id).toSet();
      if (!courtIds.any(bookedCourtIds.contains)) continue;

      // Block every hour in the booked range
      final startHour = b.startTimeOfDay.hour;
      final endHour   = b.endTimeOfDay.hour;
      for (int h = startHour; h < endHour; h++) {
        hours.add(h);
      }
    }
    return hours;
  }
}
