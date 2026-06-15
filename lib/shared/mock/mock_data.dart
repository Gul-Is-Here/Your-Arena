import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Models
// ─────────────────────────────────────────────────────────────────────────────

class MockArena {
  final String id;
  final String name;
  final String city;
  final String area;
  final String sport;
  final double rating;
  final int reviewCount;
  final double pricePerHour;
  final int openHour;
  final int closeHour;
  final List<String> facilities;
  final String address;
  final String ownerName;
  final String ownerPhone;
  final String jazzcashNumber;
  final String accountTitle;
  final String description;
  final bool isVerified;
  final bool isIndoor;

  const MockArena({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.sport,
    required this.rating,
    required this.reviewCount,
    required this.pricePerHour,
    required this.openHour,
    required this.closeHour,
    required this.facilities,
    required this.address,
    required this.ownerName,
    required this.ownerPhone,
    required this.jazzcashNumber,
    required this.accountTitle,
    required this.description,
    this.isVerified = false,
    this.isIndoor = false,
  });

  double get advanceAmount => pricePerHour * 0.40;
}

class MockBooking {
  final String id;
  final MockArena arena;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final double totalPrice;
  final String status; // pending_payment | payment_submitted | confirmed | rejected | completed | cancelled
  final String? transactionId;

  const MockBooking({
    required this.id,
    required this.arena,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.status,
    this.transactionId,
  });

  double get advanceAmount => totalPrice * 0.40;

  String get statusLabel {
    switch (status) {
      case 'payment_submitted': return 'Pending Confirmation';
      case 'confirmed':         return 'Confirmed';
      case 'rejected':          return 'Rejected';
      case 'completed':         return 'Completed';
      case 'cancelled':         return 'Cancelled';
      default:                  return 'Awaiting Payment';
    }
  }
}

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
//  Mock Arenas (8 arenas)
// ─────────────────────────────────────────────────────────────────────────────

final List<MockArena> mockArenas = [
  const MockArena(
    id: 'a1',
    name: 'Champions Cricket Ground',
    city: 'Karachi', area: 'DHA Phase 5',
    sport: 'Cricket', rating: 4.8, reviewCount: 124,
    pricePerHour: 3500, openHour: 6, closeHour: 23,
    facilities: ['Floodlights', 'Parking', 'Changing Rooms', 'Cafeteria', 'Scoreboard'],
    address: 'Plot 12, Street 4, DHA Phase 5, Karachi',
    ownerName: 'Ali Hassan', ownerPhone: '03001234567',
    jazzcashNumber: '03001234567', accountTitle: 'Ali Hassan',
    description: 'Professional-grade cricket ground with full pitch, floodlights, and scoreboard. Ideal for corporate matches and tournaments.',
    isVerified: true, isIndoor: false,
  ),
  const MockArena(
    id: 'a2',
    name: 'Green Turf Football Arena',
    city: 'Karachi', area: 'Gulshan-e-Iqbal',
    sport: 'Football', rating: 4.5, reviewCount: 89,
    pricePerHour: 2500, openHour: 7, closeHour: 22,
    facilities: ['Artificial Turf', 'Floodlights', 'Parking', 'Water Dispenser'],
    address: 'Block 13-D, Gulshan-e-Iqbal, Karachi',
    ownerName: 'Zain Ahmed', ownerPhone: '03111234567',
    jazzcashNumber: '03111234567', accountTitle: 'Zain Ahmed',
    description: 'Top-quality 7-a-side football turf with international standard artificial grass.',
    isVerified: true, isIndoor: false,
  ),
  const MockArena(
    id: 'a3',
    name: 'Smash Badminton Club',
    city: 'Karachi', area: 'Clifton',
    sport: 'Badminton', rating: 4.7, reviewCount: 67,
    pricePerHour: 1200, openHour: 7, closeHour: 23,
    facilities: ['AC', 'Changing Rooms', 'Racket Rental', 'Shuttlecock Available'],
    address: 'Block 5, Clifton, Karachi',
    ownerName: 'Sara Khan', ownerPhone: '03211234567',
    jazzcashNumber: '03211234567', accountTitle: 'Sara Khan',
    description: 'Air-conditioned indoor badminton courts with professional flooring.',
    isVerified: true, isIndoor: true,
  ),
  const MockArena(
    id: 'a4',
    name: 'ProSquash Center',
    city: 'Lahore', area: 'Gulberg',
    sport: 'Squash', rating: 4.9, reviewCount: 203,
    pricePerHour: 1500, openHour: 6, closeHour: 22,
    facilities: ['AC', 'Glass Court', 'Coaching Available', 'Pro Shop'],
    address: 'Main Boulevard, Gulberg III, Lahore',
    ownerName: 'Kamran Mir', ownerPhone: '03321234567',
    jazzcashNumber: '03321234567', accountTitle: 'Kamran Mir',
    description: 'International standard glass-walled squash courts. Home to Lahore Open championships.',
    isVerified: true, isIndoor: true,
  ),
  const MockArena(
    id: 'a5',
    name: 'Slam Dunk Basketball Arena',
    city: 'Islamabad', area: 'F-7',
    sport: 'Basketball', rating: 4.4, reviewCount: 45,
    pricePerHour: 2000, openHour: 8, closeHour: 22,
    facilities: ['Indoor Court', 'AC', 'Scoreboard', 'Parking'],
    address: 'F-7 Markaz, Islamabad',
    ownerName: 'Usman Raza', ownerPhone: '03451234567',
    jazzcashNumber: '03451234567', accountTitle: 'Usman Raza',
    description: 'Full-size indoor basketball court with NCAA regulation hoops and hardwood flooring.',
    isVerified: false, isIndoor: true,
  ),
  const MockArena(
    id: 'a6',
    name: 'Spike Volleyball Court',
    city: 'Karachi', area: 'North Nazimabad',
    sport: 'Volleyball', rating: 4.2, reviewCount: 31,
    pricePerHour: 1200, openHour: 9, closeHour: 21,
    facilities: ['Net & Poles', 'Changing Rooms', 'Parking'],
    address: 'Block H, North Nazimabad, Karachi',
    ownerName: 'Hamza Sheikh', ownerPhone: '03011234567',
    jazzcashNumber: '03011234567', accountTitle: 'Hamza Sheikh',
    description: 'Well-maintained outdoor and indoor volleyball courts available for hire.',
    isVerified: false, isIndoor: false,
  ),
  const MockArena(
    id: 'a7',
    name: 'Lahore Sports Complex',
    city: 'Lahore', area: 'Model Town',
    sport: 'Cricket', rating: 4.6, reviewCount: 158,
    pricePerHour: 3000, openHour: 6, closeHour: 23,
    facilities: ['Floodlights', 'Pitch Covers', 'Pavilion', 'Cafeteria', 'Parking'],
    address: 'Model Town Link Road, Lahore',
    ownerName: 'Bilal Chaudhry', ownerPhone: '03051234567',
    jazzcashNumber: '03051234567', accountTitle: 'Bilal Chaudhry',
    description: 'Multi-sport complex in the heart of Model Town. Cricket, football, and more.',
    isVerified: true, isIndoor: false,
  ),
  const MockArena(
    id: 'a8',
    name: 'Faisalabad Football Club',
    city: 'Faisalabad', area: 'Peoples Colony',
    sport: 'Football', rating: 4.3, reviewCount: 52,
    pricePerHour: 2000, openHour: 8, closeHour: 21,
    facilities: ['Artificial Turf', 'Changing Rooms', 'Floodlights'],
    address: 'Peoples Colony No.1, Faisalabad',
    ownerName: 'Tariq Butt', ownerPhone: '03411234567',
    jazzcashNumber: '03411234567', accountTitle: 'Tariq Butt',
    description: 'Quality turf football ground with night matches available.',
    isVerified: false, isIndoor: false,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Bookings
// ─────────────────────────────────────────────────────────────────────────────

final List<MockBooking> mockBookings = [
  MockBooking(
    id: 'b1', arena: mockArenas[0],
    date: DateTime.now().add(const Duration(days: 2)),
    startTime: const TimeOfDay(hour: 18, minute: 0),
    endTime: const TimeOfDay(hour: 20, minute: 0),
    totalPrice: 7000, status: 'confirmed', transactionId: 'JZC-2024-001',
  ),
  MockBooking(
    id: 'b2', arena: mockArenas[1],
    date: DateTime.now().add(const Duration(days: 1)),
    startTime: const TimeOfDay(hour: 16, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    totalPrice: 2500, status: 'payment_submitted', transactionId: 'JZC-2024-002',
  ),
  MockBooking(
    id: 'b3', arena: mockArenas[2],
    date: DateTime.now().subtract(const Duration(days: 5)),
    startTime: const TimeOfDay(hour: 10, minute: 0),
    endTime: const TimeOfDay(hour: 11, minute: 0),
    totalPrice: 1200, status: 'completed',
  ),
  MockBooking(
    id: 'b4', arena: mockArenas[3],
    date: DateTime.now().subtract(const Duration(days: 10)),
    startTime: const TimeOfDay(hour: 14, minute: 0),
    endTime: const TimeOfDay(hour: 15, minute: 0),
    totalPrice: 1500, status: 'completed',
  ),
  MockBooking(
    id: 'b5', arena: mockArenas[0],
    date: DateTime.now().subtract(const Duration(days: 3)),
    startTime: const TimeOfDay(hour: 8, minute: 0),
    endTime: const TimeOfDay(hour: 9, minute: 0),
    totalPrice: 3500, status: 'cancelled',
  ),
  MockBooking(
    id: 'b6', arena: mockArenas[4],
    date: DateTime.now().add(const Duration(days: 4)),
    startTime: const TimeOfDay(hour: 20, minute: 0),
    endTime: const TimeOfDay(hour: 21, minute: 0),
    totalPrice: 2000, status: 'rejected',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Mock Reviews
// ─────────────────────────────────────────────────────────────────────────────

final List<MockReview> mockReviews = [
  MockReview(id: 'r1', userName: 'Ahmed Ali', userInitials: 'AA', rating: 5.0,
    comment: 'Excellent ground! Floodlights are super bright. Will definitely book again.',
    date: DateTime.now().subtract(const Duration(days: 3))),
  MockReview(id: 'r2', userName: 'Bilal Khan', userInitials: 'BK', rating: 4.0,
    comment: 'Good facility overall. Changing rooms could be cleaner.',
    date: DateTime.now().subtract(const Duration(days: 7))),
  MockReview(id: 'r3', userName: 'Sara Ahmed', userInitials: 'SA', rating: 5.0,
    comment: 'Perfect booking experience. Owner was very professional.',
    date: DateTime.now().subtract(const Duration(days: 14))),
  MockReview(id: 'r4', userName: 'Omar Farooq', userInitials: 'OF', rating: 4.0,
    comment: 'Value for money. Pitch is well maintained.',
    date: DateTime.now().subtract(const Duration(days: 21))),
  MockReview(id: 'r5', userName: 'Fatima Sheikh', userInitials: 'FS', rating: 5.0,
    comment: 'Amazing experience! Highly recommended for corporate events.',
    date: DateTime.now().subtract(const Duration(days: 30))),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Helper
// ─────────────────────────────────────────────────────────────────────────────

IconData sportIcon(String sport) {
  switch (sport.toLowerCase()) {
    case 'cricket':    return Icons.sports_cricket;
    case 'football':   return Icons.sports_soccer;
    case 'badminton':  return Icons.sports_tennis;
    case 'squash':     return Icons.sports_tennis;
    case 'basketball': return Icons.sports_basketball;
    case 'volleyball': return Icons.sports_volleyball;
    default:           return Icons.sports;
  }
}
