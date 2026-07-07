import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/errors/app_exception.dart';
import 'package:your_arena/core/services/location_service.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class HomeController extends GetxController {
  // ── Repository ─────────────────────────────────────────────────────────────
  late final IArenaRepository _arenaRepo;

  final isLoading = false.obs;
  final selectedCity = 'Karachi'.obs;
  final selectedSport = 'All'.obs;
  final searchQuery = ''.obs;
  final sortBy = 'rating'.obs;
  final filterMinPrice = 0.0.obs;
  final filterMaxPrice = 10000.0.obs;
  final favoriteIds = <String>{}.obs;

  final allArenas = <ArenaModel>[].obs;
  final featuredArenas = <ArenaModel>[].obs;

  // ── Near Me state ──────────────────────────────────────────────────────────
  final isNearMeActive = false.obs;
  final isLocating = false.obs;
  final nearMeRadius = 10.0.obs; // km, default 10 km
  final userLat = Rxn<double>();
  final userLng = Rxn<double>();
  // arena.id → distance in km (populated when near me is active)
  final arenaDistances = <String, double>{}.obs;

  final searchController = TextEditingController();

  // ── Filtered list (respects near-me or city mode) ─────────────────────────
  List<ArenaModel> get filteredArenas {
    var list = _baseList();
    list = _applyTextAndSportAndPrice(list);
    _sortList(list);
    return list;
  }

  // The "Nearby Arenas" grid on the home screen
  List<ArenaModel> get nearbyArenas {
    if (isNearMeActive.value && userLat.value != null) {
      // Already filtered & sorted by distance
      return filteredArenas.take(20).toList();
    }
    // Filter by selected city (case-insensitive)
    final cityFiltered = allArenas.where((a) =>
        a.city.toLowerCase() == selectedCity.value.toLowerCase()).toList();

    // If the selected city has arenas, show up to 6; otherwise fall back to
    // all active arenas so approved arenas are always visible.
    return (cityFiltered.isNotEmpty ? cityFiltered : allArenas).take(6).toList();
  }

  List<ArenaModel> get favoriteArenas =>
      allArenas.where((a) => favoriteIds.contains(a.id)).toList();

  // ── Init ──────────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _arenaRepo = Get.find<IArenaRepository>();
    searchController
        .addListener(() => searchQuery.value = searchController.text);
    _loadData();
  }

  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      // Customers only see approved (active) arenas
      final active = await _arenaRepo.getArenas(status: 'active');
      allArenas.assignAll(active);
      featuredArenas.assignAll(active.where((a) => a.isFeatured).take(5).toList());
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[HomeController._loadData] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[HomeController._loadData] ERROR: $e\n$st');
      AppSnackbar.error('Failed to load arenas. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Near Me ───────────────────────────────────────────────────────────────

  /// Requests location, builds distance map, activates near-me mode.
  Future<void> activateNearMe() async {
    if (isNearMeActive.value) {
      // Toggle off
      deactivateNearMe();
      return;
    }

    isLocating.value = true;
    final pos = await LocationService.getCurrentPosition();
    isLocating.value = false;

    if (pos == null) {
      AppSnackbar.warning(
        'Please enable location permission in Settings to use Near Me.',
      );
      return;
    }

    userLat.value = pos.latitude;
    userLng.value = pos.longitude;
    _rebuildDistances();
    isNearMeActive.value = true;
    // Clear city filter while near-me is active
    selectedCity.value = 'All';
  }

  void deactivateNearMe() {
    isNearMeActive.value = false;
    arenaDistances.clear();
    userLat.value = null;
    userLng.value = null;
    selectedCity.value = 'Karachi';
  }

  void setRadius(double km) {
    nearMeRadius.value = km;
    if (isNearMeActive.value) _rebuildDistances();
  }

  void _rebuildDistances() {
    if (userLat.value == null) return;
    final distances = <String, double>{};
    for (final a in allArenas) {
      distances[a.id] = LocationService.distanceKm(
          userLat.value!, userLng.value!, a.lat, a.lng);
    }
    arenaDistances.assignAll(distances);
  }

  /// Distance string for a given arena id (empty if near-me not active or unknown)
  String distanceLabelFor(String arenaId) {
    final km = arenaDistances[arenaId];
    if (km == null) return '';
    return LocationService.distanceLabel(km);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  List<ArenaModel> _baseList() {
    var list = allArenas.toList();
    if (isNearMeActive.value && userLat.value != null) {
      // Filter by radius
      list = list.where((a) {
        final d = arenaDistances[a.id] ?? double.infinity;
        return d <= nearMeRadius.value;
      }).toList();
    } else if (selectedCity.value != 'All') {
      // Case-insensitive city match
      list = list.where((a) =>
          a.city.toLowerCase() == selectedCity.value.toLowerCase()).toList();
    }
    return list;
  }

  List<ArenaModel> _applyTextAndSportAndPrice(List<ArenaModel> list) {
    if (selectedSport.value != 'All') {
      list = list
          .where((a) => a.sports.contains(selectedSport.value))
          .toList();
    }
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where((a) =>
              a.name.toLowerCase().contains(q) ||
              a.area.toLowerCase().contains(q) ||
              a.city.toLowerCase().contains(q) ||
              a.sports.any((s) => s.toLowerCase().contains(q)))
          .toList();
    }
    list = list
        .where((a) =>
            a.pricePerHour >= filterMinPrice.value &&
            a.pricePerHour <= filterMaxPrice.value)
        .toList();
    return list;
  }

  void _sortList(List<ArenaModel> list) {
    if (isNearMeActive.value && userLat.value != null) {
      // Sort by distance by default when near-me active
      list.sort((a, b) => (arenaDistances[a.id] ?? double.infinity)
          .compareTo(arenaDistances[b.id] ?? double.infinity));
      return;
    }
    switch (sortBy.value) {
      case 'price_asc':
        list.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
        break;
      case 'price_desc':
        list.sort((a, b) => b.pricePerHour.compareTo(a.pricePerHour));
        break;
      case 'reviews':
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
      default:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
  }

  // ── City / Sport / Filters ────────────────────────────────────────────────

  void selectCity(String city) {
    if (isNearMeActive.value) deactivateNearMe();
    selectedCity.value = city;
  }

  void selectSport(String sport) => selectedSport.value = sport;
  void setSortBy(String s) => sortBy.value = s;

  void applyPriceFilter(double min, double max) {
    filterMinPrice.value = min;
    filterMaxPrice.value = max;
  }

  Future<void> refresh() => _loadData();

  void resetFilters() {
    selectedSport.value = 'All';
    filterMinPrice.value = 0;
    filterMaxPrice.value = 10000;
    sortBy.value = 'rating';
    searchController.clear();
    if (isNearMeActive.value) deactivateNearMe();
  }

  void toggleFavorite(String id) {
    if (favoriteIds.contains(id))
      favoriteIds.remove(id);
    else
      favoriteIds.add(id);
  }

  bool isFavorite(String id) => favoriteIds.contains(id);

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
