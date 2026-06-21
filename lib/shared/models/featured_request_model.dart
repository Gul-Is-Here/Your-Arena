import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/core/services/firebase_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FeaturedRequestModel — an owner's request to boost their arena.
///
///  Firestore path: featuredRequests/{requestId}
///
///  Status flow:
///    pending_payment  →  payment_submitted  →  active / rejected
///    active           →  expired  (checked client-side via endDate)
/// ─────────────────────────────────────────────────────────────────────────────

class FeaturedRequestModel {
  const FeaturedRequestModel({
    required this.id,
    required this.arenaId,
    required this.arenaName,
    required this.ownerId,
    required this.durationDays,
    required this.amount,
    required this.status,
    required this.requestedAt,
    this.startDate,
    this.endDate,
    this.rejectionReason,
    this.paymentScreenshotUrl,
  });

  final String id;
  final String arenaId;

  /// Denormalised for display without extra read
  final String arenaName;
  final String ownerId;

  final int durationDays;
  final double amount;

  /// pending_payment | payment_submitted | active | rejected | expired
  final String status;

  final DateTime requestedAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? rejectionReason;

  /// URL of the JazzCash payment screenshot in Firebase Storage
  final String? paymentScreenshotUrl;

  // ── Computed ──────────────────────────────────────────────────────────────

  bool get isActive =>
      status == 'active' &&
      endDate != null &&
      endDate!.isAfter(DateTime.now());

  bool get isPendingReview => status == 'payment_submitted';

  int get daysLeft {
    if (!isActive) return 0;
    return endDate!.difference(DateTime.now()).inDays + 1;
  }

  double get pricePerDay => durationDays > 0 ? amount / durationDays : 0;

  // ── Firestore serialisation ───────────────────────────────────────────────

  factory FeaturedRequestModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return FeaturedRequestModel(
      id:                   doc.id,
      arenaId:              d['arenaId']              as String? ?? '',
      arenaName:            d['arenaName']            as String? ?? '',
      ownerId:              d['ownerId']              as String? ?? '',
      durationDays:         (d['durationDays']        as num?)?.toInt()    ?? 0,
      amount:               (d['amount']              as num?)?.toDouble() ?? 0,
      status:               d['status']               as String? ?? 'pending_payment',
      requestedAt:          FirebaseService.fromTimestamp(d['requestedAt']),
      startDate: d['startDate'] != null
          ? FirebaseService.fromTimestamp(d['startDate'])
          : null,
      endDate: d['endDate'] != null
          ? FirebaseService.fromTimestamp(d['endDate'])
          : null,
      rejectionReason:      d['rejectionReason']      as String?,
      paymentScreenshotUrl: d['paymentScreenshotUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'arenaId':             arenaId,
        'arenaName':           arenaName,
        'ownerId':             ownerId,
        'durationDays':        durationDays,
        'amount':              amount,
        'status':              status,
        'requestedAt':         FirebaseService.toTimestamp(requestedAt),
        if (startDate != null) 'startDate': FirebaseService.toTimestamp(startDate!),
        if (endDate   != null) 'endDate':   FirebaseService.toTimestamp(endDate!),
        if (rejectionReason      != null) 'rejectionReason':      rejectionReason,
        if (paymentScreenshotUrl != null) 'paymentScreenshotUrl': paymentScreenshotUrl,
      };

  // ── copyWith ──────────────────────────────────────────────────────────────

  FeaturedRequestModel copyWith({
    String? arenaId,
    String? arenaName,
    String? ownerId,
    int? durationDays,
    double? amount,
    String? status,
    DateTime? requestedAt,
    DateTime? startDate,
    DateTime? endDate,
    String? rejectionReason,
    String? paymentScreenshotUrl,
  }) =>
      FeaturedRequestModel(
        id:                   id,
        arenaId:              arenaId              ?? this.arenaId,
        arenaName:            arenaName            ?? this.arenaName,
        ownerId:              ownerId              ?? this.ownerId,
        durationDays:         durationDays         ?? this.durationDays,
        amount:               amount               ?? this.amount,
        status:               status               ?? this.status,
        requestedAt:          requestedAt          ?? this.requestedAt,
        startDate:            startDate            ?? this.startDate,
        endDate:              endDate              ?? this.endDate,
        rejectionReason:      rejectionReason      ?? this.rejectionReason,
        paymentScreenshotUrl: paymentScreenshotUrl ?? this.paymentScreenshotUrl,
      );

  @override
  String toString() =>
      'FeaturedRequestModel(id: $id, arena: $arenaName, status: $status)';
}
