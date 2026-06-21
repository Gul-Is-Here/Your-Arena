import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart'; // users, bookings, featured still mock
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class AdminController extends GetxController {
  // ── Repository ────────────────────────────────────────────────────────────
  late final IArenaRepository _arenaRepo;

  // ── UI state ──────────────────────────────────────────────────────────────
  final selectedTabIndex = 0.obs;
  final isLoading        = false.obs;

  // ── Data — arenas from Firestore; rest still mock ─────────────────────────
  final arenas           = <ArenaModel>[].obs;
  final owners           = <MockOwner>[].obs;
  final customers        = <MockCustomer>[].obs;
  final bookings         = <MockBooking>[].obs;
  final featuredRequests = <MockFeaturedRequest>[].obs;

  // ── Filters ──────────────────────────────────────────────────────────────
  final arenaStatusFilter    = 'all'.obs;
  final bookingStatusFilter  = 'all'.obs;
  final featuredStatusFilter = 'all'.obs;
  final userTab              = 0.obs;
  final searchQuery          = ''.obs;

  // ── Platform settings (mock toggles) ─────────────────────────────────────
  final bookingsEnabled    = true.obs;
  final maintenanceMode    = false.obs;
  final commissionPercent  = 5.obs;
  final requireArenaVerify = true.obs;
  final allowGuestBrowse   = true.obs;

  @override
  void onInit() {
    super.onInit();
    _arenaRepo = Get.find<IArenaRepository>();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;
    try {
      // Arenas — real Firestore data
      final all = await _arenaRepo.getArenas();
      arenas.assignAll(all);
    } catch (e, st) {
      // ignore: avoid_print
      print('[AdminController._load] ERROR: $e\n$st');
      AppSnackbar.error('Failed to load arenas');
    } finally {
      isLoading.value = false;
    }

    // Still-mock data
    owners.assignAll(mockOwners);
    customers.assignAll(mockCustomers);
    bookings.assignAll(mockBookings);
    featuredRequests.assignAll(mockFeaturedRequests);
  }

  // ── Computed ──────────────────────────────────────────────────────────────

  List<ArenaModel> get filteredArenas {
    var list = arenas.toList();
    if (arenaStatusFilter.value != 'all') {
      list = list.where((a) => a.status == arenaStatusFilter.value).toList();
    }
    final q = searchQuery.value.toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((a) =>
          a.name.toLowerCase().contains(q) ||
          a.city.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  List<MockOwner> get filteredOwners {
    final q = searchQuery.value.toLowerCase();
    if (q.isEmpty) return owners.toList();
    return owners.where((o) =>
        o.name.toLowerCase().contains(q) ||
        o.city.toLowerCase().contains(q)).toList();
  }

  List<MockCustomer> get filteredCustomers {
    final q = searchQuery.value.toLowerCase();
    if (q.isEmpty) return customers.toList();
    return customers.where((c) =>
        c.name.toLowerCase().contains(q) ||
        c.city.toLowerCase().contains(q)).toList();
  }

  List<MockBooking> get filteredBookings {
    var list = bookings.toList();
    if (bookingStatusFilter.value != 'all') {
      list = list.where((b) => b.status == bookingStatusFilter.value).toList();
    }
    return list..sort((a, b) => b.date.compareTo(a.date));
  }

  int get pendingArenaCount =>
      arenas.where((a) => a.status == 'pending').length;

  int get pendingFeaturedCount =>
      featuredRequests.where((r) => r.status == 'payment_submitted').length;

  List<MockFeaturedRequest> get filteredFeaturedRequests {
    var list = featuredRequests.toList();
    if (featuredStatusFilter.value == 'pending') {
      list = list.where((r) => r.status == 'payment_submitted').toList();
    } else if (featuredStatusFilter.value != 'all') {
      list = list.where((r) => r.status == featuredStatusFilter.value).toList();
    }
    return list..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  }

  int get activeArenaCount =>
      arenas.where((a) => a.status == 'active').length;

  double get totalPlatformRevenue => mockAdminStats.totalPlatformRevenue;
  List<double> get weeklyRevenue   => mockAdminStats.weeklyRevenue;
  List<int>    get weeklyBookings  => mockAdminStats.weeklyBookings;

  // ── Arena actions — write to Firestore + optimistic update ───────────────

  Future<void> approveArena(String arenaId) async {
    try {
      await _arenaRepo.updateArenaStatus(arenaId, 'active', isVerified: true);
      _updateLocal(arenaId, 'active', isVerified: true);
      AppSnackbar.success('Arena approved and is now live!');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[approveArena] ERROR: $e\n$st');
      AppSnackbar.error('Failed to approve arena: ${e.toString()}');
    }
  }

  Future<void> rejectArena(String arenaId, String reason) async {
    if (reason.trim().isEmpty) {
      AppSnackbar.warning('Please provide a rejection reason');
      return;
    }
    try {
      await _arenaRepo.updateArenaStatus(arenaId, 'suspended');
      _updateLocal(arenaId, 'suspended');
      AppSnackbar.info('Arena rejected');
      Get.back();
      Get.back(); // also close the dialog
    } catch (e, st) {
      // ignore: avoid_print
      print('[rejectArena] ERROR: $e\n$st');
      AppSnackbar.error('Failed to reject arena: ${e.toString()}');
    }
  }

  Future<void> suspendArena(String arenaId) async {
    try {
      await _arenaRepo.updateArenaStatus(arenaId, 'suspended');
      _updateLocal(arenaId, 'suspended');
      AppSnackbar.warning('Arena suspended');
      Get.back();
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[suspendArena] ERROR: $e\n$st');
      AppSnackbar.error('Failed to suspend arena: ${e.toString()}');
    }
  }

  Future<void> reactivateArena(String arenaId) async {
    try {
      await _arenaRepo.updateArenaStatus(arenaId, 'active');
      _updateLocal(arenaId, 'active');
      AppSnackbar.success('Arena reactivated');
      Get.back();
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[reactivateArena] ERROR: $e\n$st');
      AppSnackbar.error('Failed to reactivate arena: ${e.toString()}');
    }
  }

  void _updateLocal(String arenaId, String status, {bool isVerified = false}) {
    final idx = arenas.indexWhere((a) => a.id == arenaId);
    if (idx == -1) return;
    arenas[idx] = arenas[idx].copyWith(
      status: status,
      isVerified: isVerified ? true : null,
    );
    arenas.refresh();
  }

  // ── Owner actions (still mock) ────────────────────────────────────────────

  void suspendOwner(String ownerId) {
    _setOwnerStatus(ownerId, 'suspended');
    AppSnackbar.warning('Owner account suspended');
    Get.back();
  }

  void reactivateOwner(String ownerId) {
    _setOwnerStatus(ownerId, 'active');
    AppSnackbar.success('Owner account reactivated');
    Get.back();
  }

  void _setOwnerStatus(String ownerId, String status) {
    final idx = owners.indexWhere((o) => o.id == ownerId);
    if (idx == -1) return;
    final o = owners[idx];
    owners[idx] = MockOwner(
      id: o.id, name: o.name, email: o.email, phone: o.phone,
      city: o.city, initials: o.initials, joinedAt: o.joinedAt,
      status: status,
    );
    owners.refresh();
  }

  // ── Customer actions (still mock) ─────────────────────────────────────────

  void suspendCustomer(String customerId) {
    _setCustomerStatus(customerId, 'suspended');
    AppSnackbar.warning('Customer account suspended');
  }

  void reactivateCustomer(String customerId) {
    _setCustomerStatus(customerId, 'active');
    AppSnackbar.success('Customer account reactivated');
  }

  void _setCustomerStatus(String customerId, String status) {
    final idx = customers.indexWhere((c) => c.id == customerId);
    if (idx == -1) return;
    final c = customers[idx];
    customers[idx] = MockCustomer(
      id: c.id, name: c.name, initials: c.initials,
      phone: c.phone, city: c.city,
      totalBookings: c.totalBookings, joinedAt: c.joinedAt,
      status: status,
    );
    customers.refresh();
  }

  // ── Featured request actions (still mock) ─────────────────────────────────

  void approveFeaturedRequest(String requestId) {
    final idx = featuredRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final r = featuredRequests[idx];
    final now = DateTime.now();
    final endDate = now.add(Duration(days: r.durationDays));
    mockFeaturedArenas[r.arenaId] = endDate;
    final updated = MockFeaturedRequest(
      id: r.id, arenaId: r.arenaId, ownerId: r.ownerId,
      durationDays: r.durationDays, amount: r.amount,
      status: 'active', requestedAt: r.requestedAt,
      startDate: now, endDate: endDate,
    );
    final gIdx = mockFeaturedRequests.indexWhere((x) => x.id == requestId);
    if (gIdx != -1) mockFeaturedRequests[gIdx] = updated;
    featuredRequests[idx] = updated;
    featuredRequests.refresh();
    AppSnackbar.success('${r.durationDays}d featured approved!');
    Get.back();
  }

  void rejectFeaturedRequest(String requestId, String reason) {
    if (reason.trim().isEmpty) {
      AppSnackbar.warning('Please provide a rejection reason');
      return;
    }
    final idx = featuredRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final r = featuredRequests[idx];
    final updated = MockFeaturedRequest(
      id: r.id, arenaId: r.arenaId, ownerId: r.ownerId,
      durationDays: r.durationDays, amount: r.amount,
      status: 'rejected', requestedAt: r.requestedAt,
      rejectionReason: reason.trim(),
    );
    final gIdx = mockFeaturedRequests.indexWhere((x) => x.id == requestId);
    if (gIdx != -1) mockFeaturedRequests[gIdx] = updated;
    featuredRequests[idx] = updated;
    featuredRequests.refresh();
    AppSnackbar.info('Featured request rejected');
    Get.back();
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  void setCommission(int pct) {
    commissionPercent.value = pct.clamp(0, 30);
    AppSnackbar.success('Commission set to $pct%');
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void goToArenaDetail(ArenaModel arena) =>
      Get.toNamed(AppRoutes.adminArenaDetail, arguments: arena);

  void goToOwnerDetail(MockOwner owner) =>
      Get.toNamed(AppRoutes.adminOwnerDetail, arguments: owner);

  void goToFeaturedRequests() =>
      Get.toNamed(AppRoutes.adminFeaturedRequests);

  void goToFeaturedDetail(MockFeaturedRequest request) =>
      Get.toNamed(AppRoutes.adminFeaturedDetail, arguments: request);

  Future<void> logout() => Get.find<AuthController>().logout();
}
