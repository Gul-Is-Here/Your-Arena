import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_rating_bar.dart';

class CustomerSearchScreen extends StatelessWidget {
  const CustomerSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            _SearchBar(ctrl: ctrl),
            _SportChips(ctrl: ctrl),
            Expanded(
              child: Obx(() {
                final list = ctrl.filteredArenas;
                if (list.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.search_off_rounded,
                          color: AppColors.darkTextHint, size: 56),
                      const SizedBox(height: 12),
                      const Text('No arenas found', style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 16,
                        fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 4),
                      const Text('Try adjusting your filters', style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkTextHint)),
                      const SizedBox(height: 20),
                      SizedBox(width: 140, child: AppButton.outline(
                        label: 'Reset Filters', onTap: ctrl.resetFilters, height: 42)),
                    ]),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _ArenaListTile(arena: list[i], ctrl: ctrl),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.ctrl});
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(children: [
      Expanded(
        child: TextField(
          controller: ctrl.searchController,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
              color: AppColors.darkTextPrimary),
          decoration: InputDecoration(
            hintText: 'Search arenas, sports, areas...',
            prefixIcon: const Icon(Icons.search_rounded,
                color: AppColors.darkTextHint, size: 20),
            suffixIcon: Obx(() => ctrl.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded,
                      color: AppColors.darkTextHint, size: 18),
                  onPressed: () {
                    ctrl.searchController.clear();
                    ctrl.searchQuery.value = '';
                  },
                )
              : const SizedBox.shrink()),
          ),
        ),
      ),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => _showFilters(context, ctrl),
        child: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.darkBorder)),
          child: const Icon(Icons.tune_rounded, color: AppColors.darkTextSecondary, size: 20),
        ),
      ),
    ]),
  );

  void _showFilters(BuildContext context, HomeController ctrl) {
    Get.bottomSheet(
      _FilterSheet(ctrl: ctrl),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _SportChips extends StatelessWidget {
  const _SportChips({required this.ctrl});
  final HomeController ctrl;
  static const _sports = ['All', 'Cricket', 'Football', 'Badminton', 'Squash', 'Basketball', 'Volleyball'];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _sports.length,
      itemBuilder: (_, i) {
        final s = _sports[i];
        return Obx(() {
          final sel = ctrl.selectedSport.value == s;
          return GestureDetector(
            onTap: () => ctrl.selectSport(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.darkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sel ? AppColors.primary : AppColors.darkBorder),
              ),
              child: Center(child: Text(s, style: TextStyle(
                fontFamily: 'Poppins', fontSize: 12,
                fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                color: sel ? AppColors.darkBg : AppColors.darkTextSecondary,
              ))),
            ),
          );
        });
      },
    ),
  );
}

class _ArenaListTile extends StatelessWidget {
  const _ArenaListTile({required this.arena, required this.ctrl});
  final MockArena arena;
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.arenaDetail, arguments: arena),
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            color: AppColors.darkCardAlt,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Icon(sportIcon(arena.sport),
              size: 36, color: AppColors.primary.withValues(alpha: 0.5))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(arena.name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                  fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary))),
            if (arena.isVerified)
              const Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
          ]),
          const SizedBox(height: 3),
          Row(children: [
            const Icon(Icons.location_on_rounded, color: AppColors.darkTextHint, size: 12),
            const SizedBox(width: 3),
            Text('${arena.area}, ${arena.city}', style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 11, color: AppColors.darkTextHint)),
          ]),
          const SizedBox(height: 5),
          AppRatingBar.display(rating: arena.rating, size: 12,
              showLabel: true, reviewCount: arena.reviewCount),
          const SizedBox(height: 5),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(arena.sport, style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 10,
                fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
            const Spacer(),
            Text('${CurrencyFormatter.format(arena.pricePerHour)}/hr',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  fontWeight: FontWeight.w700, color: AppColors.primary)),
          ]),
        ])),
      ]),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.ctrl});
  final HomeController ctrl;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late double _min, _max;
  late String _sort;

  @override
  void initState() {
    super.initState();
    _min  = widget.ctrl.filterMinPrice.value;
    _max  = widget.ctrl.filterMaxPrice.value;
    _sort = widget.ctrl.sortBy.value;
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 24),
    decoration: const BoxDecoration(color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 40, height: 4,
          decoration: BoxDecoration(color: AppColors.darkBorder, borderRadius: BorderRadius.circular(2)))),
      const SizedBox(height: 18),
      const Text('Filter & Sort', style: TextStyle(fontFamily: 'Poppins', fontSize: 18,
          fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
      const SizedBox(height: 20),
      Row(children: [
        const Text('Price Range', style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
            fontWeight: FontWeight.w500, color: AppColors.darkTextPrimary)),
        const Spacer(),
        Text('${CurrencyFormatter.format(_min)} – ${CurrencyFormatter.format(_max)}',
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.primary, fontWeight: FontWeight.w600)),
      ]),
      RangeSlider(
        values: RangeValues(_min, _max), min: 0, max: 10000, divisions: 20,
        activeColor: AppColors.primary, inactiveColor: AppColors.darkBorder,
        onChanged: (r) => setState(() { _min = r.start; _max = r.end; }),
      ),
      const SizedBox(height: 12),
      const Text('Sort By', style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
          fontWeight: FontWeight.w500, color: AppColors.darkTextPrimary)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _SortChip('Top Rated',      'rating',     _sort == 'rating',     () => setState(() => _sort = 'rating')),
        _SortChip('Price: Low–High','price_asc',  _sort == 'price_asc',  () => setState(() => _sort = 'price_asc')),
        _SortChip('Price: High–Low','price_desc', _sort == 'price_desc', () => setState(() => _sort = 'price_desc')),
        _SortChip('Most Reviews',   'reviews',    _sort == 'reviews',    () => setState(() => _sort = 'reviews')),
      ]),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: AppButton.outline(label: 'Reset', onTap: () {
          widget.ctrl.resetFilters(); Get.back();
        })),
        const SizedBox(width: 12),
        Expanded(child: AppButton(label: 'Apply', onTap: () {
          widget.ctrl.applyPriceFilter(_min, _max);
          widget.ctrl.setSortBy(_sort);
          Get.back();
        })),
      ]),
    ]),
  );

  Widget _SortChip(String label, String val, bool sel, VoidCallback tap) =>
    GestureDetector(onTap: tap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: sel ? AppColors.primary : AppColors.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: sel ? AppColors.primary : AppColors.darkBorder),
      ),
      child: Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
          color: sel ? AppColors.darkBg : AppColors.darkTextSecondary)),
    ));
}
