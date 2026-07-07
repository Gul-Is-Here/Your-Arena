import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/booking_model.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_booking_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_booking_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class BookingController extends GetxController {
  // ── Repository ────────────────────────────────────────────────────────────
  late final IBookingRepository _bookingRepo;

  // ── Booking flow ──────────────────────────────────────────────────────────
  final selectedArena  = Rxn<ArenaModel>();
  final selectedCourts = <CourtModel>[].obs;
  final selectedDate   = Rxn<DateTime>();
  final selectedSlots  = <TimeOfDay>[].obs;

  // ── Real-time slot availability ───────────────────────────────────────────
  /// Hours (0–23) already booked for the selected arena/date/courts.
  final bookedSlotHours     = <int>{}.obs;
  final isLoadingSlots      = false.obs;

  // ── Payment flow ──────────────────────────────────────────────────────────
  final transactionIdCtrl = TextEditingController();
  final screenshotPath    = Rxn<String>();
  final isSubmitting      = false.obs;

  // ── My bookings ───────────────────────────────────────────────────────────
  final isLoading   = false.obs;
  final allBookings = <BookingModel>[].obs;
  StreamSubscription<List<BookingModel>>? _bookingsSub;

  // ── Review ────────────────────────────────────────────────────────────────
  final reviewRating       = 0.0.obs;
  final reviewCtrl         = TextEditingController();
  final isSubmittingReview = false.obs;

  // ── Computed ──────────────────────────────────────────────────────────────

  List<BookingModel> get upcomingBookings => allBookings
      .where((b) => b.status == 'confirmed' || b.status == 'payment_submitted')
      .toList();

  List<BookingModel> get pastBookings =>
      allBookings.where((b) => b.status == 'completed').toList();

  List<BookingModel> get cancelledBookings => allBookings
      .where((b) => b.status == 'cancelled' || b.status == 'rejected')
      .toList();

  double get totalHourlyRate =>
      selectedCourts.fold(0.0, (sum, c) => sum + c.pricePerHour);

  double get totalAmount => selectedCourts.isEmpty
      ? 0
      : totalHourlyRate * (selectedSlots.isEmpty ? 1 : selectedSlots.length);

  int get discountPercent =>
      selectedArena.value?.activeDiscountPercent ?? 0;

  double get discountAmount => totalAmount * discountPercent / 100;

  double get discountedTotalAmount => totalAmount - discountAmount;

  String get advanceLabel => CurrencyFormatter.advanceLabel(discountedTotalAmount);

  bool isCourtSelected(String courtId) =>
      selectedCourts.any((c) => c.id == courtId);

  @override
  void onInit() {
    super.onInit();
    _bookingRepo = Get.find<IBookingRepository>();
    _subscribeBookings();
  }

  void _subscribeBookings() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    isLoading.value = true;
    _bookingsSub?.cancel();
    _bookingsSub = _bookingRepo.streamBookingsByCustomer(uid).listen(
      (list) {
        // ── Detect status changes on existing bookings ─────────────────────
        // Show snackbar when owner confirms or rejects a pending booking.
        if (allBookings.isNotEmpty) {
          final prevMap = {for (final b in allBookings) b.id: b.status};
          for (final b in list) {
            final prev = prevMap[b.id];
            if (prev == 'payment_submitted' && b.status == 'confirmed') {
              AppSnackbar.success(
                'Booking Confirmed! ${b.arenaName} — ${b.courtNames}',
              );
            } else if (prev == 'payment_submitted' && b.status == 'rejected') {
              AppSnackbar.error(
                b.ownerNote?.isNotEmpty == true
                    ? 'Booking Rejected: ${b.ownerNote}'
                    : '${b.arenaName} booking was declined by the owner',
              );
            }
          }
        }

        allBookings.assignAll(list);
        isLoading.value = false;
      },
      onError: (e, st) {
        // ignore: avoid_print
        print('[BookingController._subscribeBookings] ERROR: $e\n$st');
        isLoading.value = false;
      },
    );
  }

  @override
  void onClose() {
    _bookingsSub?.cancel();
    reviewCtrl.dispose();
    transactionIdCtrl.dispose();
    super.onClose();
  }

  // ── Court selection ───────────────────────────────────────────────────────

  void enterArena(ArenaModel arena) {
    selectedArena.value = arena;
    selectedCourts.clear();
    selectedSlots.clear();
    bookedSlotHours.clear();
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
    // Refresh slot availability when court selection changes
    _loadBookedSlots();
  }

  // ── Slot selection ────────────────────────────────────────────────────────

  void proceedToSlotSelection() {
    if (selectedCourts.isEmpty) {
      AppSnackbar.warning('Please select at least one court to book');
      return;
    }
    selectedSlots.clear();
    _loadBookedSlots(); // load fresh availability for the current date
    Get.toNamed(AppRoutes.slotSelection);
  }

  void selectDate(DateTime d) {
    selectedDate.value = d;
    _loadBookedSlots();
  }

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

  bool isSlotUnavailable(TimeOfDay slot) =>
      bookedSlotHours.contains(slot.hour);

  List<TimeOfDay> generateSlots() {
    final a = selectedArena.value;
    if (a == null) return [];
    return List.generate(
      a.closeHour - a.openHour,
      (i) => TimeOfDay(hour: a.openHour + i, minute: 0),
    );
  }

  /// Load real booked slot hours from Firestore for the selected
  /// arena + date + courts combination.
  Future<void> _loadBookedSlots() async {
    final arena = selectedArena.value;
    final date  = selectedDate.value;
    if (arena == null || date == null || selectedCourts.isEmpty) return;

    isLoadingSlots.value = true;
    try {
      // FirebaseBookingRepository exposes this as a concrete method
      final repo = _bookingRepo as FirebaseBookingRepository;
      final hours = await repo.getBookedSlotHours(
        arenaId:  arena.id,
        courtIds: selectedCourts.map((c) => c.id).toList(),
        date:     date,
      );
      bookedSlotHours.assignAll(hours);
    } catch (e, st) {
      // ignore: avoid_print
      print('[_loadBookedSlots] ERROR: $e\n$st');
      // Non-critical — UI falls back to showing all slots as available
    } finally {
      isLoadingSlots.value = false;
    }
  }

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

  // ── Submit payment proof → Firestore ─────────────────────────────────────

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

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty) {
        AppSnackbar.error('Not signed in. Please log in and try again.');
        return;
      }

      // ── Get customer name + phone from AuthController ─────────────────────
      final userModel      = Get.find<AuthController>().currentUser.value;
      final customerName   = userModel?.name  ?? FirebaseAuth.instance.currentUser?.displayName ?? 'Customer';
      final customerPhone  = userModel?.phone ?? '';

      final a = selectedArena.value!;
      final sortedSlots = List<TimeOfDay>.from(selectedSlots)
        ..sort((a, b) => a.hour.compareTo(b.hour));

      // ── Upload screenshot to Firebase Storage ─────────────────────────────
      final ts  = DateTime.now().millisecondsSinceEpoch;
      final ref = FirebaseStorage.instance
          .ref('payment_screenshots/$uid/$ts.jpg');
      // ignore: avoid_print
      print('[BookingController] Uploading screenshot → ${ref.fullPath}');
      await ref.putFile(File(screenshotPath.value!));
      final screenshotUrl = await ref.getDownloadURL();
      // ignore: avoid_print
      print('[BookingController] Screenshot url: $screenshotUrl');

      // ── Build BookingModel ────────────────────────────────────────────────
      String _fmt(int h) => '${h.toString().padLeft(2, '0')}:00';
      final startHour = sortedSlots.first.hour;
      final endHour   = sortedSlots.last.hour + 1;
      final disc      = discountPercent; // capture before clearing

      final booking = BookingModel(
        id:                   '',      // Firestore will generate
        arenaId:              a.id,
        arenaName:            a.name,
        arenaArea:            a.area,
        arenaCity:            a.city,
        ownerId:              a.ownerId,
        ownerPhone:           a.ownerPhone,
        jazzcashNumber:       a.jazzcashNumber,
        customerId:           uid,
        customerName:         customerName,
        customerPhone:        customerPhone,
        courts: selectedCourts.map((c) => BookedCourt(
          id:           c.id,
          name:         c.name,
          sport:        c.sport,
          pricePerHour: c.pricePerHour,
        )).toList(),
        date:                 selectedDate.value!,
        startTime:            _fmt(startHour),
        endTime:              _fmt(endHour),
        totalPrice:           discountedTotalAmount,
        discountPercent:      disc,
        status:               'payment_submitted',
        transactionId:        transactionIdCtrl.text.trim(),
        paymentScreenshotUrl: screenshotUrl,
        createdAt:            DateTime.now(),
      );

      // ── Write to Firestore ────────────────────────────────────────────────
      final docId = await _bookingRepo.createBooking(booking);
      // ignore: avoid_print
      print('[BookingController] Booking created: $docId');

      // Optimistic local insert
      allBookings.insert(0, booking.copyWith(id: docId));

      isSubmitting.value = false;
      Get.offAllNamed(AppRoutes.bookingPending);
    } catch (e, st) {
      // ignore: avoid_print
      print('[submitPaymentProof] ERROR: $e\n$st');
      isSubmitting.value = false;
      AppSnackbar.error('Failed to submit: ${e.toString()}');
    }
  }

  // ── Review ────────────────────────────────────────────────────────────────

  Future<void> submitReview(String bookingId) async {
    if (reviewRating.value == 0) {
      AppSnackbar.warning('Please select a rating');
      return;
    }
    isSubmittingReview.value = true;
    // TODO: write to Firestore reviews collection
    await Future.delayed(const Duration(milliseconds: 800));
    isSubmittingReview.value = false;
    AppSnackbar.success('Review submitted. Thank you!');
    Get.back();
  }

  // ── Cancel ────────────────────────────────────────────────────────────────

  Future<void> cancelBooking(String bookingId) async {
    final idx = allBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    try {
      await _bookingRepo.updateBookingStatus(bookingId, 'cancelled');
      allBookings[idx] = allBookings[idx].copyWith(status: 'cancelled');
      allBookings.refresh();
      AppSnackbar.info('Booking cancelled');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[cancelBooking] ERROR: $e\n$st');
      AppSnackbar.error('Failed to cancel: ${e.toString()}');
    }
  }

}
