import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/core/services/firebase_service.dart';
import 'package:your_arena/shared/models/court_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  ArenaModel — a sports arena with embedded courts.
///
///  Firestore path: arenas/{arenaId}
///
///  Courts are stored as an embedded array — avoids extra reads when listing.
///  Featured promotion: stored as [featuredUntil] Timestamp on the document
///  (replaces the mock global map pattern).
/// ─────────────────────────────────────────────────────────────────────────────

class ArenaModel {
  const ArenaModel({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.address,
    required this.description,
    required this.openHour,
    required this.closeHour,
    required this.facilities,
    required this.courts,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerId,
    required this.jazzcashNumber,
    required this.accountTitle,
    required this.status,
    required this.createdAt,
    this.isVerified = false,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.lat = 0.0,
    this.lng = 0.0,
    this.discountPercent = 0,
    this.featuredUntil,
    this.coverImageUrl,
    this.imageUrls = const [],
  });

  final String id;
  final String name;
  final String city;
  final String area;
  final String address;
  final String description;

  final int openHour;
  final int closeHour;

  /// Arena-wide facilities: Parking, Cafeteria, Changing Rooms, etc.
  final List<String> facilities;

  /// Courts embedded — no subcollection needed.
  final List<CourtModel> courts;

  // ── Owner ─────────────────────────────────────────────────────────────────
  final String ownerName;
  final String ownerPhone;
  final String ownerId;
  final String jazzcashNumber;
  final String accountTitle;

  // ── Status & verification ─────────────────────────────────────────────────
  /// 'pending' | 'active' | 'suspended'
  final String status;
  final bool isVerified;

  // ── Ratings ───────────────────────────────────────────────────────────────
  final double rating;
  final int reviewCount;

  // ── Location ──────────────────────────────────────────────────────────────
  final double lat;
  final double lng;

  // ── Promotions ────────────────────────────────────────────────────────────
  /// 0 = no discount; set by admin
  final int discountPercent;

  /// Non-null and in the future while a featured promotion is active.
  final DateTime? featuredUntil;

  // ── Media ─────────────────────────────────────────────────────────────────
  /// All uploaded photo URLs. First element is used as the cover image.
  final List<String> imageUrls;

  /// Legacy single-URL field — kept for backward compat. Prefer [imageUrls].
  final String? coverImageUrl;

  /// The best available cover image URL. Returns first imageUrl or falls back
  /// to the legacy coverImageUrl field.
  String? get coverImage =>
      imageUrls.isNotEmpty ? imageUrls.first : coverImageUrl;

  final DateTime createdAt;

  // ── Computed — mirrors MockArena helpers ──────────────────────────────────

  /// Unique sport types across all courts.
  List<String> get sports => courts.map((c) => c.sport).toSet().toList();

  /// Single sport name or "Multi-sport".
  String get sport => sports.length == 1 ? sports.first : 'Multi-sport';

  double get minPrice =>
      courts.isEmpty ? 0 : courts.map((c) => c.pricePerHour).reduce(min);

  double get maxPrice =>
      courts.isEmpty ? 0 : courts.map((c) => c.pricePerHour).reduce(max);

  /// Alias used by cards that expect a single price.
  double get pricePerHour => minPrice;

  bool get hasIndoorCourt => courts.any((c) => c.isIndoor);

  double get advanceAmount => minPrice * 0.40;

  String get priceRangeLabel => minPrice == maxPrice
      ? 'PKR ${minPrice.toStringAsFixed(0)}'
      : 'PKR ${minPrice.toStringAsFixed(0)} – ${maxPrice.toStringAsFixed(0)}';

  // ── Discount helpers ──────────────────────────────────────────────────────

  bool get hasDiscount => discountPercent > 0;

  double get discountedMinPrice => minPrice * (1 - discountPercent / 100);
  double get discountedMaxPrice => maxPrice * (1 - discountPercent / 100);

  String get discountedPriceRangeLabel =>
      discountedMinPrice == discountedMaxPrice
          ? 'PKR ${discountedMinPrice.toStringAsFixed(0)}'
          : 'PKR ${discountedMinPrice.toStringAsFixed(0)} – ${discountedMaxPrice.toStringAsFixed(0)}';

  double get savingPerHour => minPrice - discountedMinPrice;

  // ── Compatibility aliases (drop-in for MockArena getters) ────────────────

  /// Alias for [discountPercent] — used by BookingController and detail screens.
  int get activeDiscountPercent => discountPercent;

  /// Alias for [hasIndoorCourt] — used by ArenaDetailScreen.
  bool get isIndoor => hasIndoorCourt;

  // ── Featured helpers ──────────────────────────────────────────────────────

  bool get isFeatured =>
      featuredUntil != null && featuredUntil!.isAfter(DateTime.now());

  int get featuredDaysLeft {
    if (!isFeatured) return 0;
    return featuredUntil!.difference(DateTime.now()).inDays + 1;
  }

  // ── Firestore serialisation ───────────────────────────────────────────────

  factory ArenaModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ArenaModel(
      id:             doc.id,
      name:           d['name']           as String? ?? '',
      city:           d['city']           as String? ?? '',
      area:           d['area']           as String? ?? '',
      address:        d['address']        as String? ?? '',
      description:    d['description']    as String? ?? '',
      openHour:       (d['openHour']      as num?)?.toInt()    ?? 6,
      closeHour:      (d['closeHour']     as num?)?.toInt()    ?? 22,
      facilities:     List<String>.from(d['facilities'] as List? ?? []),
      courts: (d['courts'] as List? ?? [])
          .map((c) => CourtModel.fromMap(c as Map<String, dynamic>))
          .toList(),
      ownerName:      d['ownerName']      as String? ?? '',
      ownerPhone:     d['ownerPhone']     as String? ?? '',
      ownerId:        d['ownerId']        as String? ?? '',
      jazzcashNumber: d['jazzcashNumber'] as String? ?? '',
      accountTitle:   d['accountTitle']   as String? ?? '',
      status:         d['status']         as String? ?? 'pending',
      isVerified:     d['isVerified']     as bool?   ?? false,
      rating:         (d['rating']        as num?)?.toDouble() ?? 0.0,
      reviewCount:    (d['reviewCount']   as num?)?.toInt()    ?? 0,
      lat:            (d['lat']           as num?)?.toDouble() ?? 0.0,
      lng:            (d['lng']           as num?)?.toDouble() ?? 0.0,
      discountPercent:(d['discountPercent'] as num?)?.toInt() ?? 0,
      featuredUntil:  d['featuredUntil'] != null
          ? FirebaseService.fromTimestamp(d['featuredUntil'])
          : null,
      coverImageUrl:  d['coverImageUrl']  as String?,
      imageUrls:      List<String>.from(d['imageUrls'] as List? ?? []),
      createdAt:      FirebaseService.fromTimestamp(d['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name':           name,
        'city':           city,
        'area':           area,
        'address':        address,
        'description':    description,
        'openHour':       openHour,
        'closeHour':      closeHour,
        'facilities':     facilities,
        'courts':         courts.map((c) => c.toMap()).toList(),
        'ownerName':      ownerName,
        'ownerPhone':     ownerPhone,
        'ownerId':        ownerId,
        'jazzcashNumber': jazzcashNumber,
        'accountTitle':   accountTitle,
        'status':         status,
        'isVerified':     isVerified,
        'rating':         rating,
        'reviewCount':    reviewCount,
        'lat':            lat,
        'lng':            lng,
        'discountPercent':discountPercent,
        'featuredUntil':  featuredUntil != null
            ? FirebaseService.toTimestamp(featuredUntil!)
            : null,
        if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
        'imageUrls':      imageUrls,
        'createdAt':      FirebaseService.toTimestamp(createdAt),
      };

  // ── copyWith ──────────────────────────────────────────────────────────────

  ArenaModel copyWith({
    String? name,
    String? city,
    String? area,
    String? address,
    String? description,
    int? openHour,
    int? closeHour,
    List<String>? facilities,
    List<CourtModel>? courts,
    String? ownerName,
    String? ownerPhone,
    String? ownerId,
    String? jazzcashNumber,
    String? accountTitle,
    String? status,
    bool? isVerified,
    double? rating,
    int? reviewCount,
    double? lat,
    double? lng,
    int? discountPercent,
    DateTime? featuredUntil,
    String? coverImageUrl,
    List<String>? imageUrls,
    DateTime? createdAt,
  }) =>
      ArenaModel(
        id:             id,
        name:           name           ?? this.name,
        city:           city           ?? this.city,
        area:           area           ?? this.area,
        address:        address        ?? this.address,
        description:    description    ?? this.description,
        openHour:       openHour       ?? this.openHour,
        closeHour:      closeHour      ?? this.closeHour,
        facilities:     facilities     ?? this.facilities,
        courts:         courts         ?? this.courts,
        ownerName:      ownerName      ?? this.ownerName,
        ownerPhone:     ownerPhone     ?? this.ownerPhone,
        ownerId:        ownerId        ?? this.ownerId,
        jazzcashNumber: jazzcashNumber ?? this.jazzcashNumber,
        accountTitle:   accountTitle   ?? this.accountTitle,
        status:         status         ?? this.status,
        isVerified:     isVerified     ?? this.isVerified,
        rating:         rating         ?? this.rating,
        reviewCount:    reviewCount    ?? this.reviewCount,
        lat:            lat            ?? this.lat,
        lng:            lng            ?? this.lng,
        discountPercent:discountPercent ?? this.discountPercent,
        featuredUntil:  featuredUntil  ?? this.featuredUntil,
        coverImageUrl:  coverImageUrl  ?? this.coverImageUrl,
        imageUrls:      imageUrls      ?? this.imageUrls,
        createdAt:      createdAt      ?? this.createdAt,
      );

  @override
  String toString() => 'ArenaModel(id: $id, name: $name, status: $status)';
}
