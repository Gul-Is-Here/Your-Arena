import 'package:your_arena/shared/models/booking_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  IBookingRepository — booking lifecycle management.
///
///  Firebase implementation: lib/shared/repositories/firebase/firebase_booking_repository.dart
///
///  Booking statuses:
///    pending_payment → payment_submitted → confirmed → completed
///                                        → rejected
///                    → cancelled  (customer cancels before owner confirms)
/// ─────────────────────────────────────────────────────────────────────────────

abstract class IBookingRepository {
  // ── Read ──────────────────────────────────────────────────────────────────

  /// All bookings for a customer. Ordered newest first.
  Future<List<BookingModel>> getBookingsByCustomer(String customerId);

  /// All bookings across an owner's arenas.
  Future<List<BookingModel>> getBookingsByOwner(String ownerId);

  /// All platform bookings — admin use only.
  Future<List<BookingModel>> getAllBookings({String? status});

  /// Single booking by ID.
  Future<BookingModel?> getBooking(String bookingId);

  /// Real-time stream for owner's booking list (live payment_submitted alerts).
  Stream<List<BookingModel>> streamBookingsByOwner(String ownerId);

  /// Real-time stream for a customer's booking list.
  Stream<List<BookingModel>> streamBookingsByCustomer(String customerId);

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Persist a new booking document. Returns the Firestore document ID.
  Future<String> createBooking(BookingModel booking);

  /// Patch the status and optional extra fields on an existing booking.
  Future<void> updateBookingStatus(
    String bookingId,
    String status, {
    String? ownerNote,
    String? paymentScreenshotUrl,
    bool? isCheckedIn,
  });
}
