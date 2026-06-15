import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class BookingController extends GetxController {
  // ── Booking flow ──────────────────────────────────────────────────────────
  final selectedArena  = Rxn<MockArena>();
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
      .where((b) => b.status == 'confirmed' || b.status == 'payment_submitted').toList();

  List<MockBooking> get pastBookings =>
      allBookings.where((b) => b.status == 'completed').toList();

  List<MockBooking> get cancelledBookings =>
      allBookings.where((b) => b.status == 'cancelled' || b.status == 'rejected').toList();

  double get totalAmount {
    final a = selectedArena.value;
    if (a == null) return 0;
    return a.pricePerHour * (selectedSlots.isEmpty ? 1 : selectedSlots.length);
  }

  String get advanceLabel => CurrencyFormatter.advanceLabel(totalAmount);

  @override
  void onInit() { super.onInit(); _loadBookings(); }

  void _loadBookings() {
    isLoading.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      allBookings.assignAll(mockBookings);
      isLoading.value = false;
    });
  }

  // ── Slot selection ────────────────────────────────────────────────────────
  void initBookingFlow(MockArena arena) {
    selectedArena.value = arena;
    selectedDate.value  = DateTime.now().add(const Duration(days: 1));
    selectedSlots.clear();
    screenshotPath.value = null;
    transactionIdCtrl.clear();
  }

  void selectDate(DateTime d) => selectedDate.value = d;

  void toggleSlot(TimeOfDay slot) {
    final exists = selectedSlots.any((s) => s.hour == slot.hour);
    if (exists) selectedSlots.removeWhere((s) => s.hour == slot.hour);
    else selectedSlots.add(slot);
  }

  bool isSlotSelected(TimeOfDay slot) => selectedSlots.any((s) => s.hour == slot.hour);

  bool isSlotBooked(TimeOfDay slot) => [9, 10, 14, 19].contains(slot.hour); // mock

  List<TimeOfDay> generateSlots() {
    final a = selectedArena.value;
    if (a == null) return [];
    return List.generate(a.closeHour - a.openHour,
        (i) => TimeOfDay(hour: a.openHour + i, minute: 0));
  }

  void proceedFromSlotSelection() {
    if (selectedSlots.isEmpty) {
      AppSnackbar.warning('Select at least one time slot');
      return;
    }
    Get.toNamed(AppRoutes.bookingSummary);
  }

  void proceedToPayment()         => Get.toNamed(AppRoutes.paymentInstructions);
  void proceedToScreenshotUpload()=> Get.toNamed(AppRoutes.screenshotUpload);

  Future<void> pickScreenshot() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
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
    await Future.delayed(const Duration(milliseconds: 1500)); // Phase 5: upload to Storage + write Firestore

    final a = selectedArena.value!;
    allBookings.insert(0, MockBooking(
      id: 'b_${DateTime.now().millisecondsSinceEpoch}',
      arena: a,
      date: selectedDate.value ?? DateTime.now().add(const Duration(days: 1)),
      startTime: selectedSlots.isNotEmpty ? selectedSlots.first : const TimeOfDay(hour: 18, minute: 0),
      endTime: TimeOfDay(hour: (selectedSlots.isNotEmpty ? selectedSlots.last.hour : 18) + 1, minute: 0),
      totalPrice: totalAmount,
      status: 'payment_submitted',
      transactionId: transactionIdCtrl.text.trim(),
    ));
    isSubmitting.value = false;
    Get.offAllNamed(AppRoutes.bookingPending);
  }

  // ── Review ────────────────────────────────────────────────────────────────
  Future<void> submitReview(String bookingId) async {
    if (reviewRating.value == 0) { AppSnackbar.warning('Please select a rating'); return; }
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
      id: b.id, arena: b.arena, date: b.date,
      startTime: b.startTime, endTime: b.endTime,
      totalPrice: b.totalPrice, status: 'cancelled',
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
