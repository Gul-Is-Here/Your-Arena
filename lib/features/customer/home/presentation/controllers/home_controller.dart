import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class HomeController extends GetxController {
  final isLoading      = false.obs;
  final selectedCity   = 'Karachi'.obs;
  final selectedSport  = 'All'.obs;
  final searchQuery    = ''.obs;
  final sortBy         = 'rating'.obs;
  final filterMinPrice = 0.0.obs;
  final filterMaxPrice = 10000.0.obs;
  final favoriteIds    = <String>{}.obs;

  final allArenas      = <MockArena>[].obs;
  final featuredArenas = <MockArena>[].obs;
  final nearbyArenas   = <MockArena>[].obs;

  final searchController = TextEditingController();

  List<MockArena> get filteredArenas {
    var list = allArenas.toList();
    if (selectedCity.value != 'All') {
      list = list.where((a) => a.city == selectedCity.value).toList();
    }
    if (selectedSport.value != 'All') {
      list = list.where((a) => a.sport == selectedSport.value).toList();
    }
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list.where((a) =>
        a.name.toLowerCase().contains(q) ||
        a.area.toLowerCase().contains(q) ||
        a.city.toLowerCase().contains(q) ||
        a.sport.toLowerCase().contains(q),
      ).toList();
    }
    list = list.where((a) =>
      a.pricePerHour >= filterMinPrice.value &&
      a.pricePerHour <= filterMaxPrice.value,
    ).toList();
    switch (sortBy.value) {
      case 'price_asc':  list.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour)); break;
      case 'price_desc': list.sort((a, b) => b.pricePerHour.compareTo(a.pricePerHour)); break;
      case 'reviews':    list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount)); break;
      default:           list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<MockArena> get favoriteArenas =>
      allArenas.where((a) => favoriteIds.contains(a.id)).toList();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() => searchQuery.value = searchController.text);
    _loadData();
  }

  void _loadData() {
    isLoading.value = true;
    Future.delayed(const Duration(milliseconds: 700), () {
      allArenas.assignAll(mockArenas);
      featuredArenas.assignAll(mockArenas.where((a) => a.rating >= 4.5).take(5).toList());
      nearbyArenas.assignAll(mockArenas.where((a) => a.city == selectedCity.value).take(4).toList());
      isLoading.value = false;
    });
  }

  void selectCity(String city) {
    selectedCity.value = city;
    nearbyArenas.assignAll(allArenas.where((a) => a.city == city || city == 'All').take(6).toList());
  }

  void selectSport(String sport) => selectedSport.value = sport;
  void setSortBy(String s)       => sortBy.value = s;

  void applyPriceFilter(double min, double max) {
    filterMinPrice.value = min;
    filterMaxPrice.value = max;
  }

  void resetFilters() {
    selectedSport.value  = 'All';
    filterMinPrice.value = 0;
    filterMaxPrice.value = 10000;
    sortBy.value         = 'rating';
    searchController.clear();
  }

  void toggleFavorite(String id) {
    if (favoriteIds.contains(id)) favoriteIds.remove(id);
    else favoriteIds.add(id);
  }

  bool isFavorite(String id) => favoriteIds.contains(id);

  @override
  void onClose() { searchController.dispose(); super.onClose(); }
}
