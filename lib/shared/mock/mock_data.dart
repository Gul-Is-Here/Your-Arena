import 'dart:math' show min, max;
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Runtime discount overrides  (Phase 0-4 mock)
//
//  Owner sets a discount → mockDiscountOverrides[arenaId] = percent.
//  Any screen reading arena.activeDiscountPercent sees the live value instantly
//  without needing to mutate const MockArena objects or share controllers.
//  Phase 5: replace with Firestore writes + real-time listeners.
// ─────────────────────────────────────────────────────────────────────────────

/// Mutable map: arenaId → discountPercent (0–50).
/// Owned by OwnerController but readable by any code that has a MockArena.
final Map<String, int> mockDiscountOverrides = {
  'a1': 10,  // Champions Cricket Ground — 10 % off as demo
  'a3': 15,  // City Sports Center        — 15 % off as demo
};

// ─────────────────────────────────────────────────────────────────────────────
//  Featured arena overrides  (Phase 0-4 mock)
//
//  When owner submits a featured request and admin approves it,
//  mockFeaturedArenas[arenaId] is set to the expiry DateTime.
//  arena.isFeatured reads this at call-time — no const mutation needed.
//  Phase 5: replace with Firestore field + server-side expiry check.
// ─────────────────────────────────────────────────────────────────────────────

/// arenaId → DateTime when the featured promotion expires.
final Map<String, DateTime> mockFeaturedArenas = {
  // Demo: a2 is currently featured for 7 days (expires in future)
  'a2': DateTime.now().add(const Duration(days: 5)),
};

// ─────────────────────────────────────────────────────────────────────────────
//  MockFeaturedRequest
// ─────────────────────────────────────────────────────────────────────────────

class MockFeaturedRequest {
  final String id;
  final String arenaId;
  final String ownerId;
  final int durationDays;
  final double amount;
  /// pending_payment | payment_submitted | active | rejected | expired
  final String status;
  final DateTime requestedAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? rejectionReason;

  const MockFeaturedRequest({
    required this.id,
    required this.arenaId,
    required this.ownerId,
    required this.durationDays,
    required this.amount,
    required this.status,
    required this.requestedAt,
    this.startDate,
    this.endDate,
    this.rejectionReason,
  });

  bool get isActive => status == 'active' &&
      endDate != null && endDate!.isAfter(DateTime.now());
}

/// All featured arena requests across the platform.
final List<MockFeaturedRequest> mockFeaturedRequests = [
  MockFeaturedRequest(
    id: 'fr1',
    arenaId: 'a2',
    ownerId: 'o1',
    durationDays: 7,
    amount: 1800,
    status: 'active',
    requestedAt: DateTime.now().subtract(const Duration(days: 3)),
    startDate: DateTime.now().subtract(const Duration(days: 2)),
    endDate: DateTime.now().add(const Duration(days: 5)),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  MockCourt
// ─────────────────────────────────────────────────────────────────────────────

class MockCourt {
  final String id;
  final String name; // "Cricket Net 1", "Padel Court A"
  final String sport; // Cricket | Football | Padel | Badminton ...
  final double pricePerHour;
  final int capacity; // max players
  final bool isIndoor;
  final String surface; // Grass | Artificial Turf | Hardwood | Concrete | Clay
  final String dimensions; // "90m × 60m", "13.4m × 6.1m" — empty if unknown
  final List<String>
      courtFeatures; // Floodlights | AC | Ball Provided | Coaching ...

  const MockCourt({
    required this.id,
    required this.name,
    required this.sport,
    required this.pricePerHour,
    required this.capacity,
    required this.surface,
    this.isIndoor = false,
    this.dimensions = '',
    this.courtFeatures = const [],
  });

  double get advanceAmount => pricePerHour * 0.40;
}

// ─────────────────────────────────────────────────────────────────────────────
//  MockArena
// ─────────────────────────────────────────────────────────────────────────────

class MockArena {
  final String id;
  final String name;
  final String city;
  final String area;
  final double rating;
  final int reviewCount;
  final int openHour;
  final int closeHour;
  final List<String>
      facilities; // arena-wide: Parking, Cafeteria, Changing Rooms…
  final String address;
  final String ownerName;
  final String ownerPhone;
  final String jazzcashNumber;
  final String accountTitle;
  final String description;
  final bool isVerified;
  final double lat;
  final double lng;
  final List<MockCourt> courts; // ← the courts inside this arena
  final String ownerId; // links to MockOwner.id
  final String status; // 'active' | 'pending' | 'suspended'
  /// Base discount set at design time (used as fallback).
  /// At runtime, [mockDiscountOverrides] takes precedence via [activeDiscountPercent].
  final int discountPercent; // 0 = no discount

  const MockArena({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.rating,
    required this.reviewCount,
    required this.openHour,
    required this.closeHour,
    required this.facilities,
    required this.address,
    required this.ownerName,
    required this.ownerPhone,
    required this.jazzcashNumber,
    required this.accountTitle,
    required this.description,
    required this.courts,
    this.isVerified = false,
    this.lat = 0.0,
    this.lng = 0.0,
    this.ownerId = '',
    this.status = 'active',
    this.discountPercent = 0,
  });

  // ── Computed helpers (backwards-compat for cards / filters) ───────────────

  /// Unique sports offered across all courts.
  List<String> get sports => courts.map((c) => c.sport).toSet().toList();

  /// Display label for sport(s).
  String get sport => sports.length == 1 ? sports.first : 'Multi-sport';

  double get minPrice =>
      courts.isEmpty ? 0 : courts.map((c) => c.pricePerHour).reduce(min);

  double get maxPrice =>
      courts.isEmpty ? 0 : courts.map((c) => c.pricePerHour).reduce(max);

  /// Used by existing cards/filters expecting a single price.
  double get pricePerHour => minPrice;

  /// True if at least one court is indoor.
  bool get isIndoor => courts.any((c) => c.isIndoor);

  double get advanceAmount => minPrice * 0.40;

  String get priceRangeLabel => minPrice == maxPrice
      ? 'PKR ${minPrice.toStringAsFixed(0)}'
      : 'PKR ${minPrice.toStringAsFixed(0)} – ${maxPrice.toStringAsFixed(0)}';

  // ── Discount helpers ──────────────────────────────────────────────────────

  /// Live discount: runtime override takes precedence over the baked-in value.
  int get activeDiscountPercent =>
      mockDiscountOverrides.containsKey(id)
          ? mockDiscountOverrides[id]!
          : discountPercent;

  bool get hasDiscount => activeDiscountPercent > 0;

  double get discountedMinPrice =>
      minPrice * (1 - activeDiscountPercent / 100);

  double get discountedMaxPrice =>
      maxPrice * (1 - activeDiscountPercent / 100);

  /// Discounted price range label for display.
  String get discountedPriceRangeLabel =>
      discountedMinPrice == discountedMaxPrice
          ? 'PKR ${discountedMinPrice.toStringAsFixed(0)}'
          : 'PKR ${discountedMinPrice.toStringAsFixed(0)} – ${discountedMaxPrice.toStringAsFixed(0)}';

  /// How much is saved per hour on the cheapest court.
  double get savingPerHour => minPrice - discountedMinPrice;

  // ── Featured promotion ──────────────────────────────────────────────────────
  /// True when this arena has an active, non-expired featured promotion.
  bool get isFeatured {
    final until = mockFeaturedArenas[id];
    return until != null && until.isAfter(DateTime.now());
  }

  /// When the current featured promotion expires, or null if not featured.
  DateTime? get featuredUntil {
    final until = mockFeaturedArenas[id];
    if (until == null || until.isBefore(DateTime.now())) return null;
    return until;
  }

  /// Remaining days of the active featured promotion (0 if not featured).
  int get featuredDaysLeft {
    final until = featuredUntil;
    if (until == null) return 0;
    return until.difference(DateTime.now()).inDays + 1;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  MockBooking
// ─────────────────────────────────────────────────────────────────────────────

class MockBooking {
  final String id;
  final MockArena arena;
  final List<MockCourt> courts; // courts booked in this session
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final double totalPrice;
  final String
      status; // pending_payment|payment_submitted|confirmed|rejected|completed|cancelled
  final String? transactionId;
  final String? ownerNote; // rejection reason or confirmation note from owner
  /// True once the owner has scanned the customer's QR at the venue entrance.
  /// Booking stays 'confirmed'; this flag just tracks physical check-in.
  final bool isCheckedIn;
  /// Discount applied at the time of booking (0 = no discount).
  /// [totalPrice] is already the post-discount value.
  final int discountPercent;

  const MockBooking({
    required this.id,
    required this.arena,
    required this.courts,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.status,
    this.transactionId,
    this.ownerNote,
    this.isCheckedIn = false,
    this.discountPercent = 0,
  });

  double get advanceAmount => totalPrice * 0.40;

  /// Price before discount was applied.
  double get originalPrice => discountPercent > 0
      ? totalPrice / (1 - discountPercent / 100)
      : totalPrice;

  /// Amount saved due to discount.
  double get discountSaving => originalPrice - totalPrice;

  /// Comma-separated court names for display.
  String get courtNames => courts.map((c) => c.name).join(', ');

  String get statusLabel {
    switch (status) {
      case 'payment_submitted':
        return 'Pending Confirmation';
      case 'confirmed':
        return 'Confirmed';
      case 'rejected':
        return 'Rejected';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Awaiting Payment';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  MockReview
// ─────────────────────────────────────────────────────────────────────────────

class MockReview {
  final String id;
  final String userName;
  final String userInitials;
  final double rating;
  final String comment;
  final DateTime date;

  const MockReview({
    required this.id,
    required this.userName,
    required this.userInitials,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Arenas — 8 arenas, each with realistic courts
// ─────────────────────────────────────────────────────────────────────────────

final List<MockArena> mockArenas = [
  // ── a1: Champions Cricket Ground ──────────────────────────────────────────
  const MockArena(
    id: 'a1',
    name: 'Champions Cricket Ground',
    city: 'Karachi',
    area: 'DHA Phase 5',
    rating: 4.8,
    reviewCount: 124,
    openHour: 6,
    closeHour: 23,
    facilities: [
      'Parking',
      'Changing Rooms',
      'Cafeteria',
      'Scoreboard',
      'Pavilion'
    ],
    address: 'Plot 12, Street 4, DHA Phase 5, Karachi',
    ownerName: 'Ali Hassan',
    ownerPhone: '03001234567',
    jazzcashNumber: '03001234567',
    accountTitle: 'Ali Hassan',
    description:
        'Professional-grade cricket facility with full ground and two dedicated practice nets. Floodlit for night matches.',
    isVerified: true,
    lat: 24.8007,
    lng: 67.0706,
    ownerId: 'o1',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a1_c1',
        name: 'Main Ground',
        sport: 'Cricket',
        pricePerHour: 3500,
        capacity: 22,
        surface: 'Grass',
        dimensions: '90m × 60m',
        courtFeatures: [
          'Floodlights',
          'Scoreboard',
          'Pavilion',
          'Pitch Covers'
        ],
      ),
      MockCourt(
        id: 'a1_c2',
        name: 'Practice Net 1',
        sport: 'Cricket',
        pricePerHour: 1200,
        capacity: 6,
        surface: 'Artificial Turf',
        dimensions: '25m × 4m',
        courtFeatures: ['Floodlights', 'Ball Provided'],
      ),
      MockCourt(
        id: 'a1_c3',
        name: 'Practice Net 2',
        sport: 'Cricket',
        pricePerHour: 1200,
        capacity: 6,
        surface: 'Artificial Turf',
        dimensions: '25m × 4m',
        courtFeatures: ['Floodlights'],
      ),
    ],
  ),

  // ── a2: Green Turf Football Arena ─────────────────────────────────────────
  const MockArena(
    id: 'a2',
    name: 'Green Turf Football Arena',
    city: 'Karachi',
    area: 'Gulshan-e-Iqbal',
    rating: 4.5,
    reviewCount: 89,
    openHour: 7,
    closeHour: 22,
    facilities: ['Parking', 'Water Dispenser', 'Changing Rooms'],
    address: 'Block 13-D, Gulshan-e-Iqbal, Karachi',
    ownerName: 'Zain Ahmed',
    ownerPhone: '03111234567',
    jazzcashNumber: '03111234567',
    accountTitle: 'Zain Ahmed',
    description:
        'Top-quality football turfs with international-standard artificial grass. Separate 7-a-side and 5-a-side pitches.',
    isVerified: true,
    lat: 24.9286,
    lng: 67.0906,
    ownerId: 'o2',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a2_c1',
        name: 'Main Turf (7-a-side)',
        sport: 'Football',
        pricePerHour: 2500,
        capacity: 14,
        surface: 'Artificial Turf',
        dimensions: '65m × 45m',
        courtFeatures: ['Floodlights', 'Ball Provided', 'Goal Posts'],
      ),
      MockCourt(
        id: 'a2_c2',
        name: 'Mini Turf (5-a-side)',
        sport: 'Football',
        pricePerHour: 1800,
        capacity: 10,
        surface: 'Artificial Turf',
        dimensions: '40m × 25m',
        courtFeatures: ['Floodlights', 'Ball Provided'],
      ),
    ],
  ),

  // ── a3: Smash Badminton Club ───────────────────────────────────────────────
  const MockArena(
    id: 'a3',
    name: 'Smash Badminton Club',
    city: 'Karachi',
    area: 'Clifton',
    rating: 4.7,
    reviewCount: 67,
    openHour: 7,
    closeHour: 23,
    facilities: ['AC', 'Changing Rooms', 'Lounge', 'Drinking Water'],
    address: 'Block 5, Clifton, Karachi',
    ownerName: 'Sara Khan',
    ownerPhone: '03211234567',
    jazzcashNumber: '03211234567',
    accountTitle: 'Sara Khan',
    description:
        'Three air-conditioned indoor badminton courts with BWF-standard flooring. Rackets and shuttlecocks available on rent.',
    isVerified: true,
    lat: 24.8226,
    lng: 67.0308,
    ownerId: 'o3',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a3_c1',
        name: 'Court A',
        sport: 'Badminton',
        pricePerHour: 900,
        capacity: 4,
        surface: 'Hardwood',
        dimensions: '13.4m × 6.1m',
        isIndoor: true,
        courtFeatures: ['AC', 'Racket Rental', 'Shuttlecock Provided'],
      ),
      MockCourt(
        id: 'a3_c2',
        name: 'Court B',
        sport: 'Badminton',
        pricePerHour: 900,
        capacity: 4,
        surface: 'Hardwood',
        dimensions: '13.4m × 6.1m',
        isIndoor: true,
        courtFeatures: ['AC', 'Racket Rental'],
      ),
      MockCourt(
        id: 'a3_c3',
        name: 'Court C',
        sport: 'Badminton',
        pricePerHour: 700,
        capacity: 4,
        surface: 'Hardwood',
        dimensions: '13.4m × 6.1m',
        isIndoor: true,
        courtFeatures: ['Racket Rental'],
      ),
    ],
  ),

  // ── a4: ProSquash Center ───────────────────────────────────────────────────
  const MockArena(
    id: 'a4',
    name: 'ProSquash Center',
    city: 'Lahore',
    area: 'Gulberg',
    rating: 4.9,
    reviewCount: 203,
    openHour: 6,
    closeHour: 22,
    facilities: ['AC', 'Pro Shop', 'Coaching', 'Changing Rooms', 'Cafeteria'],
    address: 'Main Boulevard, Gulberg III, Lahore',
    ownerName: 'Kamran Mir',
    ownerPhone: '03321234567',
    jazzcashNumber: '03321234567',
    accountTitle: 'Kamran Mir',
    description:
        'International-standard glass-walled squash courts. Home to Lahore Open championships. Certified coaching available.',
    isVerified: true,
    lat: 31.5204,
    lng: 74.3587,
    ownerId: 'o4',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a4_c1',
        name: 'Glass Court 1',
        sport: 'Squash',
        pricePerHour: 1000,
        capacity: 2,
        surface: 'Hardwood',
        dimensions: '9.75m × 6.4m',
        isIndoor: true,
        courtFeatures: ['AC', 'Glass Back Wall', 'Coaching Available'],
      ),
      MockCourt(
        id: 'a4_c2',
        name: 'Glass Court 2',
        sport: 'Squash',
        pricePerHour: 1000,
        capacity: 2,
        surface: 'Hardwood',
        dimensions: '9.75m × 6.4m',
        isIndoor: true,
        courtFeatures: ['AC', 'Glass Back Wall'],
      ),
      MockCourt(
        id: 'a4_c3',
        name: 'Pro Court (Premium)',
        sport: 'Squash',
        pricePerHour: 1500,
        capacity: 2,
        surface: 'Hardwood',
        dimensions: '9.75m × 6.4m',
        isIndoor: true,
        courtFeatures: [
          'AC',
          'Full Glass Surround',
          'Coaching Available',
          'Video Recording'
        ],
      ),
    ],
  ),

  // ── a5: Slam Dunk Basketball Arena ────────────────────────────────────────
  const MockArena(
    id: 'a5',
    name: 'Slam Dunk Basketball Arena',
    city: 'Islamabad',
    area: 'F-7',
    rating: 4.4,
    reviewCount: 45,
    openHour: 8,
    closeHour: 22,
    facilities: ['AC', 'Scoreboard', 'Parking', 'Drinking Water'],
    address: 'F-7 Markaz, Islamabad',
    ownerName: 'Usman Raza',
    ownerPhone: '03451234567',
    jazzcashNumber: '03451234567',
    accountTitle: 'Usman Raza',
    description:
        'Full indoor basketball facility with NBA-regulation full court and two separate half courts. Air-conditioned.',
    isVerified: false,
    lat: 33.7294,
    lng: 73.0931,
    ownerId: 'o5',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a5_c1',
        name: 'Full Court',
        sport: 'Basketball',
        pricePerHour: 2500,
        capacity: 10,
        surface: 'Hardwood',
        dimensions: '28m × 15m',
        isIndoor: true,
        courtFeatures: [
          'AC',
          'Scoreboard',
          'Ball Provided',
          'Regulation Hoops'
        ],
      ),
      MockCourt(
        id: 'a5_c2',
        name: 'Half Court A',
        sport: 'Basketball',
        pricePerHour: 1400,
        capacity: 5,
        surface: 'Hardwood',
        dimensions: '14m × 15m',
        isIndoor: true,
        courtFeatures: ['AC', 'Ball Provided'],
      ),
      MockCourt(
        id: 'a5_c3',
        name: 'Half Court B',
        sport: 'Basketball',
        pricePerHour: 1400,
        capacity: 5,
        surface: 'Hardwood',
        dimensions: '14m × 15m',
        isIndoor: true,
        courtFeatures: ['AC', 'Ball Provided'],
      ),
    ],
  ),

  // ── a6: Spike Volleyball Court ────────────────────────────────────────────
  const MockArena(
    id: 'a6',
    name: 'Spike Volleyball Court',
    city: 'Karachi',
    area: 'North Nazimabad',
    rating: 4.2,
    reviewCount: 31,
    openHour: 9,
    closeHour: 21,
    facilities: ['Changing Rooms', 'Parking', 'Drinking Water'],
    address: 'Block H, North Nazimabad, Karachi',
    ownerName: 'Hamza Sheikh',
    ownerPhone: '03011234567',
    jazzcashNumber: '03011234567',
    accountTitle: 'Hamza Sheikh',
    description:
        'Indoor and outdoor volleyball courts with professional nets. Great for recreational and competitive play.',
    isVerified: false,
    lat: 24.9445,
    lng: 67.0459,
    ownerId: 'o6',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a6_c1',
        name: 'Indoor Court',
        sport: 'Volleyball',
        pricePerHour: 1200,
        capacity: 12,
        surface: 'Hardwood',
        dimensions: '18m × 9m',
        isIndoor: true,
        courtFeatures: ['AC', 'Net & Poles', 'Ball Provided'],
      ),
      MockCourt(
        id: 'a6_c2',
        name: 'Outdoor Court',
        sport: 'Volleyball',
        pricePerHour: 800,
        capacity: 12,
        surface: 'Concrete',
        dimensions: '18m × 9m',
        courtFeatures: ['Floodlights', 'Net & Poles'],
      ),
    ],
  ),

  // ── a7: Lahore Sports Complex — MULTI-SPORT ──────────────────────────────
  const MockArena(
    id: 'a7',
    name: 'Lahore Sports Complex',
    city: 'Lahore',
    area: 'Model Town',
    rating: 4.6,
    reviewCount: 158,
    openHour: 6,
    closeHour: 23,
    facilities: [
      'Parking',
      'Cafeteria',
      'Changing Rooms',
      'Pavilion',
      'First Aid'
    ],
    address: 'Model Town Link Road, Lahore',
    ownerName: 'Bilal Chaudhry',
    ownerPhone: '03051234567',
    jazzcashNumber: '03051234567',
    accountTitle: 'Bilal Chaudhry',
    description:
        'Lahore\'s premier multi-sport complex. Cricket, football, and padel under one roof.',
    isVerified: true,
    lat: 31.4701,
    lng: 74.3217,
    ownerId: 'o1',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a7_c1',
        name: 'Cricket Ground',
        sport: 'Cricket',
        pricePerHour: 3000,
        capacity: 22,
        surface: 'Grass',
        dimensions: '90m × 60m',
        courtFeatures: [
          'Floodlights',
          'Pavilion',
          'Pitch Covers',
          'Scoreboard'
        ],
      ),
      MockCourt(
        id: 'a7_c2',
        name: 'Football Turf',
        sport: 'Football',
        pricePerHour: 2500,
        capacity: 14,
        surface: 'Artificial Turf',
        dimensions: '65m × 45m',
        courtFeatures: ['Floodlights', 'Ball Provided', 'Goal Posts'],
      ),
      MockCourt(
        id: 'a7_c3',
        name: 'Padel Court A',
        sport: 'Padel',
        pricePerHour: 2000,
        capacity: 4,
        surface: 'Artificial Turf',
        dimensions: '20m × 10m',
        isIndoor: true,
        courtFeatures: ['AC', 'Glass Walls', 'Ball Provided', 'Racket Rental'],
      ),
      MockCourt(
        id: 'a7_c4',
        name: 'Padel Court B',
        sport: 'Padel',
        pricePerHour: 2000,
        capacity: 4,
        surface: 'Artificial Turf',
        dimensions: '20m × 10m',
        isIndoor: true,
        courtFeatures: ['Glass Walls', 'Ball Provided', 'Racket Rental'],
      ),
    ],
  ),

  // ── a8: Faisalabad Football Club ──────────────────────────────────────────
  const MockArena(
    id: 'a8',
    name: 'Faisalabad Football Club',
    city: 'Faisalabad',
    area: 'Peoples Colony',
    rating: 4.3,
    reviewCount: 52,
    openHour: 8,
    closeHour: 21,
    facilities: ['Floodlights', 'Changing Rooms', 'Parking'],
    address: 'Peoples Colony No.1, Faisalabad',
    ownerName: 'Tariq Butt',
    ownerPhone: '03411234567',
    jazzcashNumber: '03411234567',
    accountTitle: 'Tariq Butt',
    description:
        'Quality turf football grounds with night matches available. Two pitches for 11-a-side and 7-a-side play.',
    isVerified: false,
    lat: 31.4504,
    lng: 73.1350,
    ownerId: 'o2',
    status: 'active',
    courts: [
      MockCourt(
        id: 'a8_c1',
        name: 'Main Ground (11-a-side)',
        sport: 'Football',
        pricePerHour: 2000,
        capacity: 22,
        surface: 'Artificial Turf',
        dimensions: '100m × 68m',
        courtFeatures: ['Floodlights', 'Goal Posts', 'Ball Provided'],
      ),
      MockCourt(
        id: 'a8_c2',
        name: 'Side Ground (7-a-side)',
        sport: 'Football',
        pricePerHour: 1500,
        capacity: 14,
        surface: 'Artificial Turf',
        dimensions: '65m × 45m',
        courtFeatures: ['Floodlights', 'Goal Posts'],
      ),
    ],
  ),

  // ── a9: Pending arena (awaiting admin approval) ───────────────────────────
  MockArena(
    id: 'a9',
    name: 'Capital Padel Club',
    city: 'Islamabad',
    area: 'E-11',
    rating: 0.0,
    reviewCount: 0,
    openHour: 8,
    closeHour: 22,
    facilities: ['Parking', 'AC', 'Changing Rooms', 'Cafeteria'],
    address: 'E-11 Sector, Islamabad',
    ownerName: 'Sara Khan',
    ownerPhone: '03211234567',
    jazzcashNumber: '03211234567',
    accountTitle: 'Sara Khan',
    description:
        'New padel facility in Islamabad. Two premium glass-walled padel courts with air conditioning.',
    ownerId: 'o3',
    status: 'pending',
    lat: 33.7215,
    lng: 73.0632,
    courts: [
      MockCourt(
        id: 'a9_c1',
        name: 'Padel Court 1',
        sport: 'Padel',
        pricePerHour: 2500,
        capacity: 4,
        surface: 'Artificial Turf',
        dimensions: '20m × 10m',
        isIndoor: true,
        courtFeatures: ['AC', 'Glass Walls', 'Ball Provided', 'Racket Rental'],
      ),
      MockCourt(
        id: 'a9_c2',
        name: 'Padel Court 2',
        sport: 'Padel',
        pricePerHour: 2500,
        capacity: 4,
        surface: 'Artificial Turf',
        dimensions: '20m × 10m',
        isIndoor: true,
        courtFeatures: ['AC', 'Glass Walls', 'Ball Provided'],
      ),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  MockOwner
// ─────────────────────────────────────────────────────────────────────────────

class MockOwner {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String status; // 'active' | 'suspended'
  final String initials;
  final DateTime joinedAt;

  const MockOwner({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.initials,
    required this.joinedAt,
    this.status = 'active',
  });

  List<MockArena> get arenas =>
      mockArenas.where((a) => a.ownerId == id).toList();

  List<MockArena> get activeArenas =>
      arenas.where((a) => a.status == 'active').toList();

  List<MockArena> get pendingArenas =>
      arenas.where((a) => a.status == 'pending').toList();

  int get totalBookings =>
      mockBookings.where((b) => b.arena.ownerId == id).length;

  double get totalEarnings => mockBookings
      .where((b) =>
          b.arena.ownerId == id &&
          (b.status == 'confirmed' || b.status == 'completed'))
      .fold(0.0, (sum, b) => sum + b.totalPrice);
}

final List<MockOwner> mockOwners = [
  MockOwner(
    id: 'o1',
    name: 'Ali Hassan',
    initials: 'AH',
    email: 'ali.hassan@example.com',
    phone: '03001234567',
    city: 'Karachi',
    status: 'active',
    joinedAt: DateTime(2023, 3, 15),
  ),
  MockOwner(
    id: 'o2',
    name: 'Zain Ahmed',
    initials: 'ZA',
    email: 'zain.ahmed@example.com',
    phone: '03111234567',
    city: 'Karachi',
    status: 'active',
    joinedAt: DateTime(2023, 5, 22),
  ),
  MockOwner(
    id: 'o3',
    name: 'Sara Khan',
    initials: 'SK',
    email: 'sara.khan@example.com',
    phone: '03211234567',
    city: 'Karachi',
    status: 'active',
    joinedAt: DateTime(2023, 8, 10),
  ),
  MockOwner(
    id: 'o4',
    name: 'Kamran Mir',
    initials: 'KM',
    email: 'kamran.mir@example.com',
    phone: '03321234567',
    city: 'Lahore',
    status: 'active',
    joinedAt: DateTime(2023, 1, 5),
  ),
  MockOwner(
    id: 'o5',
    name: 'Usman Raza',
    initials: 'UR',
    email: 'usman.raza@example.com',
    phone: '03451234567',
    city: 'Islamabad',
    status: 'active',
    joinedAt: DateTime(2024, 2, 18),
  ),
  MockOwner(
    id: 'o6',
    name: 'Hamza Sheikh',
    initials: 'HS',
    email: 'hamza.sheikh@example.com',
    phone: '03011234567',
    city: 'Karachi',
    status: 'active',
    joinedAt: DateTime(2024, 4, 1),
  ),
];

/// The currently "logged in" owner for the Owner role demo.
/// Owner o1 (Ali Hassan) owns a1 + a7 — two arenas for a rich demo.
MockOwner get currentOwner => mockOwners[0];

// ─────────────────────────────────────────────────────────────────────────────
//  MockCustomer
// ─────────────────────────────────────────────────────────────────────────────

class MockCustomer {
  final String id;
  final String name;
  final String initials;
  final String phone;
  final String city;
  final String status; // 'active' | 'suspended'
  final DateTime joinedAt;
  final int totalBookings;   // mock count — Phase 5: query Firestore

  const MockCustomer({
    required this.id,
    required this.name,
    required this.initials,
    required this.phone,
    required this.city,
    required this.totalBookings,
    required this.joinedAt,
    this.status = 'active',
  });
}

final List<MockCustomer> mockCustomers = [
  MockCustomer(id: 'cu1', name: 'Ahmed Raza',      initials: 'AR', phone: '03001112233', city: 'Karachi',   totalBookings: 14, joinedAt: DateTime(2023, 4, 10)),
  MockCustomer(id: 'cu2', name: 'Bilal Tariq',     initials: 'BT', phone: '03111112233', city: 'Lahore',    totalBookings: 8,  joinedAt: DateTime(2023, 7, 22)),
  MockCustomer(id: 'cu3', name: 'Fatima Malik',    initials: 'FM', phone: '03211112233', city: 'Islamabad', totalBookings: 5,  joinedAt: DateTime(2023, 9, 15)),
  MockCustomer(id: 'cu4', name: 'Omar Sheikh',     initials: 'OS', phone: '03331112233', city: 'Karachi',   totalBookings: 21, joinedAt: DateTime(2023, 2, 3)),
  MockCustomer(id: 'cu5', name: 'Sana Javed',      initials: 'SJ', phone: '03451112233', city: 'Rawalpindi',totalBookings: 3,  joinedAt: DateTime(2024, 1, 18)),
  MockCustomer(id: 'cu6', name: 'Hassan Noor',     initials: 'HN', phone: '03561112233', city: 'Lahore',    totalBookings: 9,  joinedAt: DateTime(2023, 11, 5)),
  MockCustomer(id: 'cu7', name: 'Zara Ansari',     initials: 'ZA', phone: '03671112233', city: 'Karachi',   totalBookings: 16, joinedAt: DateTime(2023, 6, 20)),
  MockCustomer(id: 'cu8', name: 'Imran Butt',      initials: 'IB', phone: '03781112233', city: 'Faisalabad',totalBookings: 7,  joinedAt: DateTime(2024, 3, 8)),
  MockCustomer(id: 'cu9', name: 'Maria Khan',      initials: 'MK', phone: '03891112233', city: 'Karachi',   totalBookings: 11, joinedAt: DateTime(2023, 8, 30), status: 'suspended'),
  MockCustomer(id: 'cu10', name: 'Usman Farooq',   initials: 'UF', phone: '03001223344', city: 'Lahore',   totalBookings: 19, joinedAt: DateTime(2023, 3, 14)),
];

// ─────────────────────────────────────────────────────────────────────────────
//  MockAdminStats
// ─────────────────────────────────────────────────────────────────────────────

class MockAdminStats {
  final int totalArenas;
  final int activeArenas;
  final int pendingArenas;
  final int suspendedArenas;
  final int totalOwners;
  final int totalCustomers;
  final int totalBookings;
  final double totalPlatformRevenue;

  /// Last 7 days revenue (index 0 = 6 days ago, index 6 = today)
  final List<double> weeklyRevenue;

  /// Bookings count for last 7 days
  final List<int> weeklyBookings;

  const MockAdminStats({
    required this.totalArenas,
    required this.activeArenas,
    required this.pendingArenas,
    required this.suspendedArenas,
    required this.totalOwners,
    required this.totalCustomers,
    required this.totalBookings,
    required this.totalPlatformRevenue,
    required this.weeklyRevenue,
    required this.weeklyBookings,
  });
}

final mockAdminStats = const MockAdminStats(
  totalArenas: 9,
  activeArenas: 8,
  pendingArenas: 1,
  suspendedArenas: 0,
  totalOwners: 6,
  totalCustomers: 248,
  totalBookings: 1843,
  totalPlatformRevenue: 2740000,
  weeklyRevenue: [85000, 112000, 98000, 145000, 132000, 178000, 156000],
  weeklyBookings: [22, 31, 27, 38, 35, 44, 41],
);

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Bookings
// ─────────────────────────────────────────────────────────────────────────────

final List<MockBooking> mockBookings = [
  MockBooking(
    id: 'b1', arena: mockArenas[0],
    courts: [mockArenas[0].courts[0]], // Main Ground
    date: DateTime.now().add(const Duration(days: 2)),
    startTime: const TimeOfDay(hour: 18, minute: 0),
    endTime: const TimeOfDay(hour: 20, minute: 0),
    totalPrice: 7000, status: 'confirmed', transactionId: 'JZC-2024-001',
  ),
  MockBooking(
    id: 'b2', arena: mockArenas[1],
    courts: [mockArenas[1].courts[0]], // Main Turf 7-a-side
    date: DateTime.now().add(const Duration(days: 1)),
    startTime: const TimeOfDay(hour: 16, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    totalPrice: 2500, status: 'payment_submitted',
    transactionId: 'JZC-2024-002',
  ),
  MockBooking(
    id: 'b3', arena: mockArenas[2],
    courts: [mockArenas[2].courts[0], mockArenas[2].courts[1]], // Court A + B
    date: DateTime.now().subtract(const Duration(days: 5)),
    startTime: const TimeOfDay(hour: 10, minute: 0),
    endTime: const TimeOfDay(hour: 11, minute: 0),
    totalPrice: 1800, status: 'completed',
  ),
  MockBooking(
    id: 'b4', arena: mockArenas[3],
    courts: [mockArenas[3].courts[2]], // Pro Court
    date: DateTime.now().subtract(const Duration(days: 10)),
    startTime: const TimeOfDay(hour: 14, minute: 0),
    endTime: const TimeOfDay(hour: 15, minute: 0),
    totalPrice: 1500, status: 'completed',
  ),
  MockBooking(
    id: 'b5', arena: mockArenas[0],
    courts: [mockArenas[0].courts[1]], // Practice Net 1
    date: DateTime.now().subtract(const Duration(days: 3)),
    startTime: const TimeOfDay(hour: 8, minute: 0),
    endTime: const TimeOfDay(hour: 9, minute: 0),
    totalPrice: 1200, status: 'cancelled',
  ),
  MockBooking(
    id: 'b6', arena: mockArenas[4],
    courts: [mockArenas[4].courts[0]], // Full Court
    date: DateTime.now().add(const Duration(days: 4)),
    startTime: const TimeOfDay(hour: 20, minute: 0),
    endTime: const TimeOfDay(hour: 21, minute: 0),
    totalPrice: 2500, status: 'rejected',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Reviews
// ─────────────────────────────────────────────────────────────────────────────

final List<MockReview> mockReviews = [
  MockReview(
      id: 'r1',
      userName: 'Ahmed Ali',
      userInitials: 'AA',
      rating: 5.0,
      comment:
          'Excellent ground! Floodlights are super bright. Will definitely book again.',
      date: DateTime.now().subtract(const Duration(days: 3))),
  MockReview(
      id: 'r2',
      userName: 'Bilal Khan',
      userInitials: 'BK',
      rating: 4.0,
      comment: 'Good facility overall. Changing rooms could be cleaner.',
      date: DateTime.now().subtract(const Duration(days: 7))),
  MockReview(
      id: 'r3',
      userName: 'Sara Ahmed',
      userInitials: 'SA',
      rating: 5.0,
      comment: 'Perfect booking experience. Owner was very professional.',
      date: DateTime.now().subtract(const Duration(days: 14))),
  MockReview(
      id: 'r4',
      userName: 'Omar Farooq',
      userInitials: 'OF',
      rating: 4.0,
      comment: 'Value for money. Pitch is well maintained.',
      date: DateTime.now().subtract(const Duration(days: 21))),
  MockReview(
      id: 'r5',
      userName: 'Fatima Sheikh',
      userInitials: 'FS',
      rating: 5.0,
      comment: 'Amazing experience! Highly recommended for corporate events.',
      date: DateTime.now().subtract(const Duration(days: 30))),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Chat Models
// ─────────────────────────────────────────────────────────────────────────────

class MockMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime timestamp;
  final bool isRead;

  const MockMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.isRead = true,
  });
}

class MockChatThread {
  final String id;
  final MockArena arena;
  final String ownerInitials;
  /// Name of the customer who initiated the chat (used in owner's inbox view)
  final String customerName;
  /// Initials of the customer (used in owner's inbox view)
  final String customerInitials;
  final List<MockMessage> messages;
  final bool hasUnread;

  const MockChatThread({
    required this.id,
    required this.arena,
    required this.ownerInitials,
    this.customerName = 'Customer',
    this.customerInitials = 'C',
    required this.messages,
    this.hasUnread = false,
  });

  MockMessage? get lastMessage => messages.isEmpty ? null : messages.last;
}

final List<MockChatThread> mockChatThreads = [
  // c1 — customer Ahmed talking to Ali Hassan (owner o1) about Elite Sports Complex (a1)
  MockChatThread(
    id: 'c1',
    arena: mockArenas[0],
    ownerInitials: 'AH',
    customerName: 'Ahmed Raza',
    customerInitials: 'AR',
    hasUnread: true,
    messages: [
      MockMessage(
          id: 'm1',
          text: 'Hi, is the ground available on Sunday evening?',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(hours: 3))),
      MockMessage(
          id: 'm2',
          text: 'Yes! We have slots from 6 PM to 10 PM. Which time suits you?',
          isMe: false,
          timestamp:
              DateTime.now().subtract(const Duration(hours: 2, minutes: 45))),
      MockMessage(
          id: 'm3',
          text: 'Can we get the 7 PM to 9 PM slot?',
          isMe: true,
          timestamp:
              DateTime.now().subtract(const Duration(hours: 2, minutes: 30))),
      MockMessage(
          id: 'm4',
          text: 'Absolutely! Please complete the booking through the app.',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          isRead: false),
    ],
  ),

  // c2 — customer chatting with Sara Khan (owner o3) about Badminton World (a3)
  MockChatThread(
    id: 'c2',
    arena: mockArenas[2],
    ownerInitials: 'SK',
    customerName: 'Bilal Ahmed',
    customerInitials: 'BA',
    hasUnread: false,
    messages: [
      MockMessage(
          id: 'm5',
          text: 'Do you provide rackets on rental?',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(days: 1))),
      MockMessage(
          id: 'm6',
          text: 'Yes, rackets are available at PKR 200 per racket per session.',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(hours: 23))),
      MockMessage(
          id: 'm7',
          text: 'Great! See you tomorrow.',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(hours: 22))),
    ],
  ),

  // c3 — customer chatting with Kamran (owner o4) about Premier Football Arena (a4)
  MockChatThread(
    id: 'c3',
    arena: mockArenas[3],
    ownerInitials: 'KM',
    customerName: 'Sara Ali',
    customerInitials: 'SA',
    hasUnread: false,
    messages: [
      MockMessage(
          id: 'm8',
          text: 'Is coaching available for beginners?',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(days: 3))),
      MockMessage(
          id: 'm9',
          text: 'Yes, we have certified coaches on weekends. PKR 1500/hour.',
          isMe: false,
          timestamp: DateTime.now()
              .subtract(const Duration(days: 2, hours: 23, minutes: 30))),
    ],
  ),

  // c4 — customer chatting with Ali Hassan (owner o1) about The Champions Arena (a7)
  // This thread appears in the OWNER's inbox (along with c1)
  MockChatThread(
    id: 'c4',
    arena: mockArenas[6],
    ownerInitials: 'AH',
    customerName: 'Usman Tariq',
    customerInitials: 'UT',
    hasUnread: true,
    messages: [
      MockMessage(
          id: 'm10',
          text: 'Hi, I want to book a court for corporate event next Saturday.',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(hours: 5))),
      MockMessage(
          id: 'm11',
          text: 'Hello! We have excellent facilities for corporate events. How many players are expected?',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 50))),
      MockMessage(
          id: 'm12',
          text: 'Around 30 people, mixed cricket and football.',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 40))),
      MockMessage(
          id: 'm13',
          text: 'Perfect! We can reserve both our cricket and football courts. Shall I send you a package quote?',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: false),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────────────────────────

IconData sportIcon(String sport) {
  switch (sport.toLowerCase()) {
    case 'cricket':
      return Icons.sports_cricket;
    case 'football':
      return Icons.sports_soccer;
    case 'badminton':
      return Icons.sports_tennis;
    case 'squash':
      return Icons.sports_tennis;
    case 'basketball':
      return Icons.sports_basketball;
    case 'volleyball':
      return Icons.sports_volleyball;
    case 'padel':
      return Icons.sports_tennis;
    default:
      return Icons.sports;
  }
}

IconData surfaceIcon(String surface) {
  switch (surface.toLowerCase()) {
    case 'grass':
      return Icons.grass_rounded;
    case 'hardwood':
      return Icons.space_dashboard_rounded;
    case 'concrete':
      return Icons.square_rounded;
    case 'clay':
      return Icons.layers_rounded;
    default:
      return Icons.grid_on_rounded; // artificial turf / default
  }
}
