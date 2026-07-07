import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart'; // bookings still mock
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/featured_request_model.dart';
import 'package:your_arena/shared/models/user_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_featured_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_user_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class AdminController extends GetxController {
  // ── Repository ────────────────────────────────────────────────────────────
  late final IArenaRepository    _arenaRepo;
  late final IUserRepository     _userRepo;
  late final IFeaturedRepository _featuredRepo;

  // ── UI state ──────────────────────────────────────────────────────────────
  final selectedTabIndex = 0.obs;
  final isLoading        = false.obs;

  // ── Data — arenas + users + featured from Firestore; bookings still mock ──
  final arenas           = <ArenaModel>[].obs;
  final owners           = <UserModel>[].obs;
  final customers        = <UserModel>[].obs;
  final bookings         = <MockBooking>[].obs;
  final featuredRequests = <FeaturedRequestModel>[].obs;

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
    _arenaRepo    = Get.find<IArenaRepository>();
    _userRepo     = Get.find<IUserRepository>();
    _featuredRepo = Get.find<IFeaturedRepository>();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;
    try {
      // Run all fetches in parallel
      final results = await Future.wait([
        _arenaRepo.getArenas(),
        _userRepo.getOwners(),
        _userRepo.getCustomers(),
        _featuredRepo.getAllRequests(),
      ]);
      arenas.assignAll(results[0] as List<ArenaModel>);
      owners.assignAll(results[1] as List<UserModel>);
      customers.assignAll(results[2] as List<UserModel>);
      featuredRequests.assignAll(results[3] as List<FeaturedRequestModel>);
    } catch (e, st) {
      // ignore: avoid_print
      print('[AdminController._load] ERROR: $e\n$st');
      AppSnackbar.error('Failed to load data');
    } finally {
      isLoading.value = false;
    }

    // Still-mock data
    bookings.assignAll(mockBookings);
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

  List<UserModel> get filteredOwners {
    final q = searchQuery.value.toLowerCase();
    if (q.isEmpty) return owners.toList();
    return owners.where((o) =>
        o.name.toLowerCase().contains(q) ||
        o.city.toLowerCase().contains(q)).toList();
  }

  List<UserModel> get filteredCustomers {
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

  List<FeaturedRequestModel> get filteredFeaturedRequests {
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

  // ── Owner actions — write to Firestore + optimistic update ──────────────

  Future<void> suspendOwner(String ownerId) async {
    try {
      await _userRepo.updateStatus(ownerId, 'suspended');
      _updateOwnerLocal(ownerId, 'suspended');
      AppSnackbar.warning('Owner account suspended');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[suspendOwner] ERROR: $e\n$st');
      AppSnackbar.error('Failed to suspend owner: ${e.toString()}');
    }
  }

  Future<void> reactivateOwner(String ownerId) async {
    try {
      await _userRepo.updateStatus(ownerId, 'active');
      _updateOwnerLocal(ownerId, 'active');
      AppSnackbar.success('Owner account reactivated');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[reactivateOwner] ERROR: $e\n$st');
      AppSnackbar.error('Failed to reactivate owner: ${e.toString()}');
    }
  }

  void _updateOwnerLocal(String uid, String status) {
    final idx = owners.indexWhere((o) => o.uid == uid);
    if (idx == -1) return;
    owners[idx] = owners[idx].copyWith(status: status);
    owners.refresh();
  }

  // ── Customer actions — write to Firestore + optimistic update ────────────

  Future<void> suspendCustomer(String customerId) async {
    try {
      await _userRepo.updateStatus(customerId, 'suspended');
      _updateCustomerLocal(customerId, 'suspended');
      AppSnackbar.warning('Customer account suspended');
    } catch (e, st) {
      // ignore: avoid_print
      print('[suspendCustomer] ERROR: $e\n$st');
      AppSnackbar.error('Failed to suspend customer: ${e.toString()}');
    }
  }

  Future<void> reactivateCustomer(String customerId) async {
    try {
      await _userRepo.updateStatus(customerId, 'active');
      _updateCustomerLocal(customerId, 'active');
      AppSnackbar.success('Customer account reactivated');
    } catch (e, st) {
      // ignore: avoid_print
      print('[reactivateCustomer] ERROR: $e\n$st');
      AppSnackbar.error('Failed to reactivate customer: ${e.toString()}');
    }
  }

  void _updateCustomerLocal(String uid, String status) {
    final idx = customers.indexWhere((c) => c.uid == uid);
    if (idx == -1) return;
    customers[idx] = customers[idx].copyWith(status: status);
    customers.refresh();
  }

  // ── Featured request actions — Firestore ─────────────────────────────────

  Future<void> approveFeaturedRequest(String requestId) async {
    final idx = featuredRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final r = featuredRequests[idx];
    final now     = DateTime.now();
    final endDate = now.add(Duration(days: r.durationDays));
    try {
      // 1. Mark request active in Firestore
      await _featuredRepo.approveRequest(requestId,
          startDate: now, endDate: endDate);
      // 2. Set featuredUntil on the arena document
      await _arenaRepo.updateFeatured(r.arenaId, endDate);
      // 3. Optimistic local updates
      featuredRequests[idx] = r.copyWith(
          status: 'active', startDate: now, endDate: endDate);
      featuredRequests.refresh();
      // Also update local arena
      final aIdx = arenas.indexWhere((a) => a.id == r.arenaId);
      if (aIdx != -1) {
        arenas[aIdx] = arenas[aIdx].copyWith(featuredUntil: endDate);
        arenas.refresh();
      }
      AppSnackbar.success('${r.durationDays}d featured approved!');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[approveFeaturedRequest] ERROR: $e\n$st');
      AppSnackbar.error('Approval failed: ${e.toString()}');
    }
  }

  Future<void> rejectFeaturedRequest(String requestId, String reason) async {
    if (reason.trim().isEmpty) {
      AppSnackbar.warning('Please provide a rejection reason');
      return;
    }
    final idx = featuredRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    try {
      await _featuredRepo.rejectRequest(requestId, reason.trim());
      featuredRequests[idx] = featuredRequests[idx].copyWith(
          status: 'rejected', rejectionReason: reason.trim());
      featuredRequests.refresh();
      AppSnackbar.info('Featured request rejected');
      Get.back();
    } catch (e, st) {
      // ignore: avoid_print
      print('[rejectFeaturedRequest] ERROR: $e\n$st');
      AppSnackbar.error('Rejection failed: ${e.toString()}');
    }
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  void setCommission(int pct) {
    commissionPercent.value = pct.clamp(0, 30);
    AppSnackbar.success('Commission set to $pct%');
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void goToArenaDetail(ArenaModel arena) =>
      Get.toNamed(AppRoutes.adminArenaDetail, arguments: arena);

  void goToOwnerDetail(UserModel owner) =>
      Get.toNamed(AppRoutes.adminOwnerDetail, arguments: owner);

  void goToFeaturedRequests() =>
      Get.toNamed(AppRoutes.adminFeaturedRequests);

  void goToFeaturedDetail(FeaturedRequestModel request) =>
      Get.toNamed(AppRoutes.adminFeaturedDetail, arguments: request);

  Future<void> logout() => Get.find<AuthController>().logout();
}
