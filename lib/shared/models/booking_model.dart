import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:your_arena/core/services/firebase_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  BookedCourt — lightweight snapshot of a court at booking time.
///
///  We store court data directly on the booking so it remains accurate even
///  if the owner later edits the court details.
/// ─────────────────────────────────────────────────────────────────────────────

class BookedCourt {
  const BookedCourt({
    required this.id,
    required this.name,
    required this.sport,
    required this.pricePerHour,
  });

  final String id;
  final String name;
  final String sport;
  final double pricePerHour;

  factory BookedCourt.fromMap(Map<String, dynamic> map) => BookedCourt(
        id:           map['id']           as String? ?? '',
        name:         map['name']         as String? ?? '',
        sport:        map['sport']        as String? ?? '',
        pricePerHour: (map['pricePerHour'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id':           id,
        'name':         name,
        'sport':        sport,
        'pricePerHour': pricePerHour,
      };
}

/// ─────────────────────────────────────────────────────────────────────────────
///  BookingModel
///
///  Firestore path: bookings/{bookingId}
///
///  startTime / endTime stored as "HH:mm" strings — simple and cross-platform.
///  Use [startTimeOfDay] / [endTimeOfDay] to get Flutter TimeOfDay objects.
/// ─────────────────────────────────────────────────────────────────────────────

class BookingModel {
  const BookingModel({
    required this.id,
    required this.arenaId,
    required this.arenaName,
    required this.ownerId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.courts,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.arenaArea = '',
    this.arenaCity = '',
    this.ownerPhone = '',
    this.jazzcashNumber = '',
    this.discountPercent = 0,
    this.transactionId,
    this.ownerNote,
    this.paymentScreenshotUrl,
    this.isCheckedIn = false,
  });

  final String id;

  // ── Arena (denormalised for display — no extra read needed) ───────────────
  final String arenaId;
  final String arenaName;
  final String ownerId;

  // ── Arena (extra denormalised fields for detail screens) ─────────────────
  final String arenaArea;
  final String arenaCity;

  // ── Owner contact (denormalised for QR + detail screens) ─────────────────
  final String ownerPhone;
  final String jazzcashNumber;

  // ── Customer ──────────────────────────────────────────────────────────────
  final String customerId;
  final String customerName;
  final String customerPhone;

  // ── Session details ───────────────────────────────────────────────────────
  final List<BookedCourt> courts;
  final DateTime date;

  /// "HH:mm" format — e.g. "09:00", "17:30"
  final String startTime;
  final String endTime;

  // ── Pricing ───────────────────────────────────────────────────────────────
  final double totalPrice;

  /// Discount applied at booking time (0 = no discount).
  /// [totalPrice] is already post-discount.
  final int discountPercent;

  // ── Status ────────────────────────────────────────────────────────────────
  /// pending_payment | payment_submitted | confirmed | rejected | completed | cancelled
  final String status;

  // ── Payment ───────────────────────────────────────────────────────────────
  final String? transactionId;
  final String? paymentScreenshotUrl;

  // ── Owner interaction ─────────────────────────────────────────────────────
  final String? ownerNote;

  /// True once the owner scans the customer QR at venue entrance.
  final bool isCheckedIn;

  final DateTime createdAt;

  // ── Computed ──────────────────────────────────────────────────────────────

  double get advanceAmount => totalPrice * 0.40;

  double get originalPrice => discountPercent > 0
      ? totalPrice / (1 - discountPercent / 100)
      : totalPrice;

  double get discountSaving => originalPrice - totalPrice;

  /// Comma-separated court names for quick display.
  String get courtNames => courts.map((c) => c.name).join(', ');

  TimeOfDay get startTimeOfDay {
    final parts = startTime.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  TimeOfDay get endTimeOfDay {
    final parts = endTime.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String get statusLabel => switch (status) {
        'payment_submitted' => 'Pending Confirmation',
        'confirmed'         => 'Confirmed',
        'rejected'          => 'Rejected',
        'completed'         => 'Completed',
        'cancelled'         => 'Cancelled',
        _                   => 'Awaiting Payment',
      };

  // ── Firestore serialisation ───────────────────────────────────────────────

  factory BookingModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return BookingModel(
      id:                   doc.id,
      arenaId:              d['arenaId']              as String? ?? '',
      arenaName:            d['arenaName']            as String? ?? '',
      arenaArea:            d['arenaArea']            as String? ?? '',
      arenaCity:            d['arenaCity']            as String? ?? '',
      ownerId:              d['ownerId']              as String? ?? '',
      ownerPhone:           d['ownerPhone']           as String? ?? '',
      jazzcashNumber:       d['jazzcashNumber']       as String? ?? '',
      customerId:           d['customerId']           as String? ?? '',
      customerName:         d['customerName']         as String? ?? '',
      customerPhone:        d['customerPhone']        as String? ?? '',
      courts: (d['courts'] as List? ?? [])
          .map((c) => BookedCourt.fromMap(c as Map<String, dynamic>))
          .toList(),
      date:        FirebaseService.fromTimestamp(d['date']),
      startTime:   d['startTime']           as String? ?? '00:00',
      endTime:     d['endTime']             as String? ?? '00:00',
      totalPrice:  (d['totalPrice']         as num?)?.toDouble() ?? 0,
      discountPercent: (d['discountPercent'] as num?)?.toInt() ?? 0,
      status:      d['status']              as String? ?? 'pending_payment',
      transactionId:       d['transactionId']       as String?,
      paymentScreenshotUrl: d['paymentScreenshotUrl'] as String?,
      ownerNote:           d['ownerNote']           as String?,
      isCheckedIn: d['isCheckedIn']          as bool?   ?? false,
      createdAt:   FirebaseService.fromTimestamp(d['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'arenaId':             arenaId,
        'arenaName':           arenaName,
        'arenaArea':           arenaArea,
        'arenaCity':           arenaCity,
        'ownerId':             ownerId,
        'ownerPhone':          ownerPhone,
        'jazzcashNumber':      jazzcashNumber,
        'customerId':          customerId,
        'customerName':        customerName,
        'customerPhone':       customerPhone,
        'courts':              courts.map((c) => c.toMap()).toList(),
        'date':                FirebaseService.toTimestamp(date),
        'startTime':           startTime,
        'endTime':             endTime,
        'totalPrice':          totalPrice,
        'discountPercent':     discountPercent,
        'status':              status,
        if (transactionId        != null) 'transactionId':        transactionId,
        if (paymentScreenshotUrl != null) 'paymentScreenshotUrl': paymentScreenshotUrl,
        if (ownerNote            != null) 'ownerNote':            ownerNote,
        'isCheckedIn':         isCheckedIn,
        'createdAt':           FirebaseService.toTimestamp(createdAt),
      };

  // ── copyWith ──────────────────────────────────────────────────────────────

  BookingModel copyWith({
    String? id,
    String? arenaId,
    String? arenaName,
    String? arenaArea,
    String? arenaCity,
    String? ownerId,
    String? ownerPhone,
    String? jazzcashNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    List<BookedCourt>? courts,
    DateTime? date,
    String? startTime,
    String? endTime,
    double? totalPrice,
    int? discountPercent,
    String? status,
    String? transactionId,
    String? paymentScreenshotUrl,
    String? ownerNote,
    bool? isCheckedIn,
    DateTime? createdAt,
  }) =>
      BookingModel(
        id:                   id                   ?? this.id,
        arenaId:              arenaId              ?? this.arenaId,
        arenaName:            arenaName            ?? this.arenaName,
        arenaArea:            arenaArea            ?? this.arenaArea,
        arenaCity:            arenaCity            ?? this.arenaCity,
        ownerId:              ownerId              ?? this.ownerId,
        ownerPhone:           ownerPhone           ?? this.ownerPhone,
        jazzcashNumber:       jazzcashNumber       ?? this.jazzcashNumber,
        customerId:           customerId           ?? this.customerId,
        customerName:         customerName         ?? this.customerName,
        customerPhone:        customerPhone        ?? this.customerPhone,
        courts:               courts               ?? this.courts,
        date:                 date                 ?? this.date,
        startTime:            startTime            ?? this.startTime,
        endTime:              endTime              ?? this.endTime,
        totalPrice:           totalPrice           ?? this.totalPrice,
        discountPercent:      discountPercent      ?? this.discountPercent,
        status:               status               ?? this.status,
        transactionId:        transactionId        ?? this.transactionId,
        paymentScreenshotUrl: paymentScreenshotUrl ?? this.paymentScreenshotUrl,
        ownerNote:            ownerNote            ?? this.ownerNote,
        isCheckedIn:          isCheckedIn          ?? this.isCheckedIn,
        createdAt:            createdAt            ?? this.createdAt,
      );

  @override
  String toString() =>
      'BookingModel(id: $id, arena: $arenaName, status: $status)';
}
