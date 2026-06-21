import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart'; // MockBooking + owner/booking helpers still mock (Phase 5)
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class OwnerController extends GetxController {
  // ── Repository ─────────────────────────────────────────────────────────────
  late final IArenaRepository _arenaRepo;

  // ── Current owner (mock profile — Phase 5 will load from Firestore) ────────
  final owner = currentOwner.obs;

  // ── Arenas — loaded from Firestore ────────────────────────────────────────
  final ownArenas = <ArenaModel>[].obs;

  // ── UI state ──────────────────────────────────────────────────────────────
  final isLoading        = false.obs;
  final selectedTabIndex = 0.obs;

  // ── Bookings ──────────────────────────────────────────────────────────────
  final allOwnerBookings    = <MockBooking>[].obs;
  final bookingFilterStatus = 'all'.obs;   // 'all'|'pending_payment'|'payment_submitted'|'confirmed'|'completed'|'cancelled'
  final selectedArenaFilter = 'all'.obs;  // 'all' | arenaId

  // ── Analytics ─────────────────────────────────────────────────────────────
  final earningsRange = 'week'.obs;   // 'week' | 'month' | 'year'

  // ── Discount management ───────────────────────────────────────────────────
  /// Reactive mirror of [mockDiscountOverrides] so owner UI rebuilds on change.
  final discountOverrides = <String, int>{}.obs;

  // ── New arena form (registration) ─────────────────────────────────────────
  final newArenaName      = ''.obs;
  final newArenaCity      = 'Karachi'.obs;
  final newArenaArea      = ''.obs;
  final newArenaAddress   = ''.obs;
  final newArenaDesc      = ''.obs;
  final newArenaOpenHour  = 6.obs;
  final newArenaCloseHour = 22.obs;
  final newArenaJazzcash  = ''.obs;
  final newArenaAccount   = ''.obs;
  final newArenaFacilities = <String>[].obs;
  final pendingCourts     = <MockCourt>[].obs;   // courts added during registration
  final isSubmittingArena = false.obs;
  final isUpdatingArena   = false.obs;

  @override
  void onInit() {
    super.onInit();
    _arenaRepo = Get.find<IArenaRepository>();
    // Seed reactive map from the global override map (includes demo discounts)
    discountOverrides.assignAll(mockDiscountOverrides);
    _loadArenas(); // bookings + featured requests are loaded after arenas resolve
  }

  // ── Data ──────────────────────────────────────────────────────────────────

  Future<void> _loadArenas() async {
    isLoading.value = true;
    try {
      // Read UID directly from FirebaseAuth — never null even if AuthController
      // was rebuilt by GetX during a route transition.
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final arenas = await _arenaRepo.getArenasByOwner(uid);
        ownArenas.assignAll(arenas);
      }
    } catch (e, st) {
      // ignore: avoid_print
      print('[_loadArenas] ERROR: $e\n$st');
    } finally {
      isLoading.value = false;
      _loadBookings();
      _loadFeaturedRequests();
    }
  }

  void _loadBookings() {
    isLoading.value = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      // Owner sees bookings for all their arenas (still mock — Phase 5)
      final myArenaIds = ownArenas.map((a) => a.id).toSet();
      allOwnerBookings.assignAll(
        myArenaIds.isEmpty
            ? <MockBooking>[]
            : mockBookings.where((b) => myArenaIds.contains(b.arena.id)).toList(),
      );
      isLoading.value = false;
    });
  }

  // ── Computed getters ──────────────────────────────────────────────────────

  List<ArenaModel> get myArenas => ownArenas.toList();

  List<MockBooking> get filteredBookings {
    var list = allOwnerBookings.toList();
    if (selectedArenaFilter.value != 'all') {
      list = list.where((b) => b.arena.id == selectedArenaFilter.value).toList();
    }
    if (bookingFilterStatus.value != 'all') {
      list = list.where((b) => b.status == bookingFilterStatus.value).toList();
    }
    return list..sort((a, b) => b.date.compareTo(a.date));
  }

  List<MockBooking> get pendingApprovals =>
      allOwnerBookings.where((b) => b.status == 'payment_submitted').toList();

  int get pendingCount => pendingApprovals.length;

  // ── KPIs for dashboard ────────────────────────────────────────────────────

  double get todayRevenue {
    final today = DateTime.now();
    return allOwnerBookings
        .where((b) =>
            b.status == 'confirmed' || b.status == 'completed'
            && b.date.day == today.day
            && b.date.month == today.month)
        .fold(0.0, (sum, b) => sum + b.totalPrice);
  }

  int get todayBookings {
    final today = DateTime.now();
    return allOwnerBookings
        .where((b) =>
            b.date.day == today.day && b.date.month == today.month)
        .length;
  }

  double get totalEarnings =>
      allOwnerBookings
          .where((b) => b.status == 'confirmed' || b.status == 'completed')
          .fold(0.0, (sum, b) => sum + b.totalPrice);

  int get confirmedThisMonth {
    final now = DateTime.now();
    return allOwnerBookings
        .where((b) =>
            b.status == 'confirmed' &&
            b.date.month == now.month &&
            b.date.year == now.year)
        .length;
  }

  /// Mock weekly revenue: 7 values (Mon→Sun) per arena aggregate
  List<double> get weeklyRevenue =>
      [24000, 31000, 18000, 42000, 37000, 55000, 48000];

  List<double> get monthlyRevenue =>
      [120000, 145000, 98000, 178000, 163000, 210000,
       190000, 155000, 195000, 220000, 185000, 240000];

  // ── Per-arena earnings breakdown ──────────────────────────────────────────
  Map<String, double> get earningsByArena {
    final map = <String, double>{};
    for (final b in allOwnerBookings) {
      if (b.status == 'confirmed' || b.status == 'completed') {
        map[b.arena.name] = (map[b.arena.name] ?? 0) + b.totalPrice;
      }
    }
    return map;
  }

  // ── Booking actions ───────────────────────────────────────────────────────

  Future<void> approveBooking(String bookingId, {String note = ''}) async {
    final idx = allOwnerBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = allOwnerBookings[idx];
    allOwnerBookings[idx] = MockBooking(
      id: b.id, arena: b.arena, courts: b.courts,
      date: b.date, startTime: b.startTime, endTime: b.endTime,
      totalPrice: b.totalPrice, transactionId: b.transactionId,
      status: 'confirmed',
      ownerNote: note.isNotEmpty ? note : 'Payment verified. See you at the arena!',
      isCheckedIn: b.isCheckedIn,
    );
    allOwnerBookings.refresh();
    AppSnackbar.success('Booking confirmed successfully');
    Get.back();
  }

  /// Check in a customer at the venue by scanning their QR code.
  /// The booking status stays 'confirmed'; [isCheckedIn] becomes true.
  Future<void> checkInBooking(String bookingId) async {
    final idx = allOwnerBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) {
      AppSnackbar.warning('Booking not found');
      return;
    }
    final b = allOwnerBookings[idx];
    if (b.isCheckedIn) {
      AppSnackbar.info('Customer already checked in');
      return;
    }
    if (b.status != 'confirmed') {
      AppSnackbar.warning('Only confirmed bookings can be checked in');
      return;
    }
    allOwnerBookings[idx] = MockBooking(
      id: b.id, arena: b.arena, courts: b.courts,
      date: b.date, startTime: b.startTime, endTime: b.endTime,
      totalPrice: b.totalPrice, transactionId: b.transactionId,
      status: 'confirmed',
      ownerNote: b.ownerNote,
      isCheckedIn: true,
    );
    allOwnerBookings.refresh();
    AppSnackbar.success('Customer checked in successfully! 🎯');
  }

  // ── Discount management ───────────────────────────────────────────────────

  /// Get the current live discount for an arena (0 if none).
  int getArenaDiscount(String arenaId) =>
      discountOverrides[arenaId] ?? 0;

  /// Set or clear a discount for [arenaId].
  /// [percent] = 0 removes the discount entirely.
  void setArenaDiscount(String arenaId, int percent) {
    if (percent == 0) {
      mockDiscountOverrides.remove(arenaId);
      discountOverrides.remove(arenaId);
    } else {
      mockDiscountOverrides[arenaId] = percent;
      discountOverrides[arenaId] = percent;
    }
    final label = percent == 0
        ? 'Discount removed'
        : '$percent% discount is now live for customers';
    AppSnackbar.success(label);
  }

  Future<void> rejectBooking(String bookingId, String reason) async {
    if (reason.trim().isEmpty) {
      AppSnackbar.warning('Please provide a rejection reason');
      return;
    }
    final idx = allOwnerBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = allOwnerBookings[idx];
    allOwnerBookings[idx] = MockBooking(
      id: b.id, arena: b.arena, courts: b.courts,
      date: b.date, startTime: b.startTime, endTime: b.endTime,
      totalPrice: b.totalPrice, transactionId: b.transactionId,
      status: 'rejected',
      ownerNote: reason.trim(),
    );
    allOwnerBookings.refresh();
    AppSnackbar.info('Booking rejected');
    Get.back();
  }

  // ── Featured arena requests ───────────────────────────────────────────────

  /// All featured requests submitted by this owner.
  final featuredRequests = <MockFeaturedRequest>[].obs;

  void _loadFeaturedRequests() {
    final myArenaIds = ownArenas.map((a) => a.id).toSet();
    featuredRequests.assignAll(
      mockFeaturedRequests
          .where((r) => myArenaIds.contains(r.arenaId))
          .toList()
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)),
    );
  }

  /// Get the active featured request for a specific arena, or null.
  MockFeaturedRequest? activeFeaturedRequest(String arenaId) {
    return featuredRequests.firstWhereOrNull(
        (r) => r.arenaId == arenaId && r.isActive);
  }

  /// Get latest pending request (awaiting payment / admin approval) for an arena.
  MockFeaturedRequest? pendingFeaturedRequest(String arenaId) {
    return featuredRequests.firstWhereOrNull(
        (r) => r.arenaId == arenaId &&
            (r.status == 'pending_payment' || r.status == 'payment_submitted'));
  }

  /// Submit a new featured arena request.
  void submitFeaturedRequest(String arenaId, int durationDays, double amount) {
    // Guard: don't allow duplicate active/pending requests
    if (pendingFeaturedRequest(arenaId) != null) {
      AppSnackbar.warning('A request for this arena is already pending');
      return;
    }
    if (activeFeaturedRequest(arenaId) != null) {
      AppSnackbar.warning('This arena is already featured');
      return;
    }
    final request = MockFeaturedRequest(
      id: 'fr_${DateTime.now().millisecondsSinceEpoch}',
      arenaId: arenaId,
      ownerId: owner.value.id,
      durationDays: durationDays,
      amount: amount,
      status: 'payment_submitted', // mock: skip pending_payment step
      requestedAt: DateTime.now(),
    );
    mockFeaturedRequests.insert(0, request);
    featuredRequests.insert(0, request);
    AppSnackbar.success(
      'Featured request submitted! Admin will review within 24 hours.',
    );
    Get.back();
  }

  // ── Arena registration ────────────────────────────────────────────────────

  void toggleFacility(String facility) {
    if (newArenaFacilities.contains(facility))
      newArenaFacilities.remove(facility);
    else
      newArenaFacilities.add(facility);
  }

  /// Returns [true] on success so the caller can show a confirmation UI.
  /// Returns [false] if validation fails or an error occurs.
  Future<bool> submitArenaRegistration({
    required List<MockCourt> courts,
    required List<String> imagePaths,
  }) async {
    if (newArenaName.value.trim().isEmpty) {
      AppSnackbar.warning('Arena name is required');
      return false;
    }
    if (newArenaArea.value.trim().isEmpty) {
      AppSnackbar.warning('Area / locality is required');
      return false;
    }
    if (courts.isEmpty) {
      AppSnackbar.warning('Add at least one court');
      return false;
    }
    if (imagePaths.length < 3) {
      AppSnackbar.warning('Upload at least 3 arena photos');
      return false;
    }

    isSubmittingArena.value = true;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

      // Convert MockCourt → CourtModel
      final courtModels = courts.asMap().entries.map((e) => CourtModel(
        id: 'court_${DateTime.now().millisecondsSinceEpoch}_${e.key}',
        name: e.value.name,
        sport: e.value.sport,
        pricePerHour: e.value.pricePerHour,
        capacity: e.value.capacity,
        surface: e.value.surface,
        isIndoor: e.value.isIndoor,
      )).toList();

      final arena = ArenaModel(
        id: '',                              // Firestore generates the ID
        name:           newArenaName.value,
        city:           newArenaCity.value,
        area:           newArenaArea.value,
        address:        newArenaAddress.value,
        description:    newArenaDesc.value,
        openHour:       newArenaOpenHour.value,
        closeHour:      newArenaCloseHour.value,
        facilities:     newArenaFacilities.toList(),
        courts:         courtModels,
        ownerName:      owner.value.name,
        ownerPhone:     '',                  // Phase 5: load from user profile
        ownerId:        uid,
        jazzcashNumber: newArenaJazzcash.value,
        accountTitle:   newArenaAccount.value,
        status:         'pending',
        createdAt:      DateTime.now(),
        // TODO Phase 4: upload imagePaths to Firebase Storage → store URLs here
      );

      await _arenaRepo.createArena(arena);

      // Reload owner arenas so the new one appears immediately
      final reloadUid = FirebaseAuth.instance.currentUser?.uid ?? uid;
      if (reloadUid.isNotEmpty) {
        final updated = await _arenaRepo.getArenasByOwner(reloadUid);
        ownArenas.assignAll(updated);
      }

      // Clear form state
      newArenaName.value    = '';
      newArenaArea.value    = '';
      newArenaAddress.value = '';
      newArenaDesc.value    = '';
      newArenaJazzcash.value = '';
      newArenaAccount.value  = '';
      pendingCourts.clear();
      newArenaFacilities.clear();

      return true;
    } catch (e, st) {
      // ignore: avoid_print
      print('[submitArenaRegistration] ERROR: $e\n$st');
      AppSnackbar.error('Submission failed: ${e.toString()}');
      return false;
    } finally {
      isSubmittingArena.value = false;
    }
  }

  // ── Arena update ──────────────────────────────────────────────────────────

  Future<bool> updateArena(ArenaModel updated) async {
    isUpdatingArena.value = true;
    try {
      await _arenaRepo.updateArena(updated);
      // Optimistic update in local list
      final idx = ownArenas.indexWhere((a) => a.id == updated.id);
      if (idx != -1) ownArenas[idx] = updated;
      AppSnackbar.success('Arena updated successfully');
      return true;
    } catch (e, st) {
      // ignore: avoid_print
      print('[updateArena] ERROR: $e\n$st');
      AppSnackbar.error('Failed to update arena. Please try again.');
      return false;
    } finally {
      isUpdatingArena.value = false;
    }
  }

  // ── Navigation ────────────────────────────────────────────────────────────

  void goToArenas()          => Get.toNamed(AppRoutes.viewArena);
  void goToEarnings()        => Get.toNamed(AppRoutes.ownerEarnings);
  void goToAnalytics()       => Get.toNamed(AppRoutes.ownerAnalytics);
  void goToRegisterArena()   => Get.toNamed(AppRoutes.arenaSetup);
  void goToFeatureArena(ArenaModel arena) =>
      Get.toNamed(AppRoutes.featureArena, arguments: arena);

  Future<void> logout() => Get.find<AuthController>().logout();
}
