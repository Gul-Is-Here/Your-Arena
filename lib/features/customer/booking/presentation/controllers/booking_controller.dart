import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/shared/mock/mock_data.dart'; // MockBooking / MockCourt still used for local booking state (Phase 5)
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class BookingController extends GetxController {
  // ── Booking flow ──────────────────────────────────────────────────────────
  final selectedArena  = Rxn<ArenaModel>();
  final selectedCourts = <CourtModel>[].obs;   // user-selected courts
  final selectedDate   = Rxn<DateTime>();
  final selectedSlots  = <TimeOfDay>[].obs;

  // ── Payment flow ──────────────────────────────────────────────────────────
  final transactionIdCtrl = TextEditingController();
  final screenshotPath    = Rxn<String>();
  final isSubmitting      = false.obs;

  // ── My bookings ───────────────────────────────────────────────────────────
  final isLoading   = false.obs;
  final allBookings = <MockBooking>[].obs;

  // ── Review ────────────────────────────────────────────────────────────────
  final reviewRating       = 0.0.obs;
  final reviewCtrl         = TextEditingController();
  final isSubmittingReview = false.obs;

  // ── Computed ──────────────────────────────────────────────────────────────
  List<MockBooking> get upcomingBookings => allBookings
      .where((b) => b.status == 'confirmed' || b.status == 'payment_submitted')
      .toList();

  List<MockBooking> get pastBookings =>
      allBookings.where((b) => b.status == 'completed').toList();

  List<MockBooking> get cancelledBookings =>
      allBookings.where((b) => b.status == 'cancelled' || b.status == 'rejected').toList();

  /// Sum of selected courts' hourly rates.
  double get totalHourlyRate =>
      selectedCourts.fold(0.0, (sum, c) => sum + c.pricePerHour);

  /// Total booking cost = hourly rate × number of hours (pre-discount).
  double get totalAmount =>
      selectedCourts.isEmpty
          ? 0
          : totalHourlyRate * (selectedSlots.isEmpty ? 1 : selectedSlots.length);

  /// Discount % from the selected arena (0 if none active).
  int get discountPercent =>
      selectedArena.value?.activeDiscountPercent ?? 0;

  /// Amount saved due to active discount.
  double get discountAmount => totalAmount * discountPercent / 100;

  /// Final price customer pays (post-discount).
  double get discountedTotalAmount => totalAmount - discountAmount;

  String get advanceLabel => CurrencyFormatter.advanceLabel(discountedTotalAmount);

  bool isCourtSelected(String courtId) =>
      selectedCourts.any((c) => c.id == courtId);

  @override
  void onInit() {
    super.onInit();
    _loadBookings();
  }

  void _loadBookings() {
    isLoading.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      allBookings.assignAll(mockBookings);
      isLoading.value = false;
    });
  }

  // ── Court selection (ArenaDetailScreen) ──────────────────────────────────

  /// Call when entering ArenaDetailScreen — resets all booking state for the
  /// given arena so court selection starts fresh.
  void enterArena(ArenaModel arena) {
    selectedArena.value = arena;
    selectedCourts.clear();
    selectedSlots.clear();
    selectedDate.value = DateTime.now().add(const Duration(days: 1));
    screenshotPath.value = null;
    transactionIdCtrl.clear();
  }

  void toggleCourt(CourtModel court) {
    final idx = selectedCourts.indexWhere((c) => c.id == court.id);
    if (idx >= 0) {
      selectedCourts.removeAt(idx);
    } else {
      selectedCourts.add(court);
    }
  }

  // ── Slot selection ────────────────────────────────────────────────────────

  /// Navigate to slot selection. Validates courts are chosen first.
  void proceedToSlotSelection() {
    if (selectedCourts.isEmpty) {
      AppSnackbar.warning('Please select at least one court to book');
      return;
    }
    selectedSlots.clear();
    Get.toNamed(AppRoutes.slotSelection);
  }

  void selectDate(DateTime d) => selectedDate.value = d;

  void toggleSlot(TimeOfDay slot) {
    final exists = selectedSlots.any((s) => s.hour == slot.hour);
    if (exists) {
      selectedSlots.removeWhere((s) => s.hour == slot.hour);
    } else {
      selectedSlots.add(slot);
    }
  }

  bool isSlotSelected(TimeOfDay slot) =>
      selectedSlots.any((s) => s.hour == slot.hour);

  /// A slot is unavailable if ANY selected court has it booked in mock data.
  bool isSlotUnavailable(TimeOfDay slot) =>
      selectedCourts.any((c) => _isCourtSlotBooked(slot.hour, c.id));

  List<TimeOfDay> generateSlots() {
    final a = selectedArena.value;
    if (a == null) return [];
    return List.generate(
      a.closeHour - a.openHour,
      (i) => TimeOfDay(hour: a.openHour + i, minute: 0),
    );
  }

  /// Deterministic mock booked hours per court.
  static const _courtBookedHours = <String, Set<int>>{
    'a1_c1': {9, 14, 19},
    'a1_c2': {10, 15},
    'a1_c3': {11, 16, 20},
    'a2_c1': {8, 12, 18},
    'a2_c2': {9, 17},
    'a3_c1': {10, 14, 19},
    'a3_c2': {11, 15},
    'a3_c3': {9, 13, 18},
    'a4_c1': {8, 12, 17},
    'a4_c2': {9, 14},
    'a4_c3': {10, 16, 20},
    'a5_c1': {9, 15, 19},
    'a5_c2': {8, 13},
    'a5_c3': {10, 14, 18},
    'a6_c1': {9, 13, 17},
    'a6_c2': {10, 15},
    'a7_c1': {8, 14, 19},
    'a7_c2': {9, 13, 18},
    'a7_c3': {10, 15, 20},
    'a7_c4': {11, 16},
    'a8_c1': {9, 14},
    'a8_c2': {8, 13, 18},
  };

  bool _isCourtSlotBooked(int hour, String courtId) =>
      (_courtBookedHours[courtId] ?? const {}).contains(hour);

  void proceedFromSlotSelection() {
    if (selectedSlots.isEmpty) {
      AppSnackbar.warning('Select at least one time slot');
      return;
    }
    Get.toNamed(AppRoutes.bookingSummary);
  }

  void proceedToPayment()          => Get.toNamed(AppRoutes.paymentInstructions);
  void proceedToScreenshotUpload() => Get.toNamed(AppRoutes.screenshotUpload);

  Future<void> pickScreenshot() async {
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (f != null) screenshotPath.value = f.path;
  }

  Future<void> submitPaymentProof() async {
    if (screenshotPath.value == null) {
      AppSnackbar.warning('Please upload your payment screenshot');
      return;
    }
    if (transactionIdCtrl.text.trim().isEmpty) {
      AppSnackbar.warning('Please enter your transaction ID');
      return;
    }
    isSubmitting.value = true;
    await Future.delayed(const Duration(milliseconds: 1500));

    final a = selectedArena.value!;
    final sortedSlots = List<TimeOfDay>.from(selectedSlots)
      ..sort((a, b) => a.hour.compareTo(b.hour));

    // Convert CourtModel → MockCourt for the still-mock booking store (Phase 5 replaces)
    final mockCourts = selectedCourts.map((c) => MockCourt(
      id: c.id, name: c.name, sport: c.sport,
      pricePerHour: c.pricePerHour, capacity: c.capacity,
      surface: c.surface, isIndoor: c.isIndoor,
      dimensions: c.dimensions, courtFeatures: c.courtFeatures,
    )).toList();

    // Convert ArenaModel → MockArena for the still-mock booking store (Phase 5 replaces)
    final mockArena = MockArena(
      id: a.id, name: a.name, city: a.city, area: a.area,
      rating: a.rating, reviewCount: a.reviewCount,
      openHour: a.openHour, closeHour: a.closeHour,
      facilities: a.facilities, address: a.address,
      ownerName: a.ownerName, ownerPhone: a.ownerPhone,
      jazzcashNumber: a.jazzcashNumber, accountTitle: a.accountTitle,
      description: a.description, courts: mockCourts,
      isVerified: a.isVerified, lat: a.lat, lng: a.lng,
      ownerId: a.ownerId, status: a.status,
      discountPercent: a.discountPercent,
    );

    final disc = discountPercent; // capture before clear
    allBookings.insert(
      0,
      MockBooking(
        id: 'b_${DateTime.now().millisecondsSinceEpoch}',
        arena: mockArena,
        courts: mockCourts,
        date: selectedDate.value ?? DateTime.now().add(const Duration(days: 1)),
        startTime: sortedSlots.isNotEmpty
            ? sortedSlots.first
            : const TimeOfDay(hour: 18, minute: 0),
        endTime: TimeOfDay(
            hour: (sortedSlots.isNotEmpty ? sortedSlots.last.hour : 18) + 1,
            minute: 0),
        totalPrice: discountedTotalAmount,  // ← post-discount price
        discountPercent: disc,
        status: 'payment_submitted',
        transactionId: transactionIdCtrl.text.trim(),
      ),
    );
    isSubmitting.value = false;
    Get.offAllNamed(AppRoutes.bookingPending);
  }

  // ── Review ────────────────────────────────────────────────────────────────
  Future<void> submitReview(String bookingId) async {
    if (reviewRating.value == 0) {
      AppSnackbar.warning('Please select a rating');
      return;
    }
    isSubmittingReview.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isSubmittingReview.value = false;
    AppSnackbar.success('Review submitted. Thank you!');
    Get.back();
  }

  // ── Cancel ────────────────────────────────────────────────────────────────
  Future<void> cancelBooking(String bookingId) async {
    final idx = allBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = allBookings[idx];
    allBookings[idx] = MockBooking(
      id: b.id,
      arena: b.arena,
      courts: b.courts,
      date: b.date,
      startTime: b.startTime,
      endTime: b.endTime,
      totalPrice: b.totalPrice,
      status: 'cancelled',
    );
    allBookings.refresh();
    AppSnackbar.info('Booking cancelled');
    Get.back();
  }

  @override
  void onClose() {
    transactionIdCtrl.dispose();
    reviewCtrl.dispose();
    super.onClose();
  }
}
