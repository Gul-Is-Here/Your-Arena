import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/shared/models/arena_model.dart';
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
            // Near Me active banner
            Obx(() {
              if (!ctrl.isNearMeActive.value) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: Row(children: [
                  const Icon(Icons.my_location_rounded,
                      size: 14, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Obx(() => Text(
                    'Showing arenas within ${ctrl.nearMeRadius.value.toInt()} km of your location',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                        color: AppColors.primary),
                  ))),
                  GestureDetector(
                    onTap: ctrl.deactivateNearMe,
                    child: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.primary),
                  ),
                ]),
              );
            }),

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
      // Near Me button
      Obx(() {
        final active = ctrl.isNearMeActive.value;
        final locating = ctrl.isLocating.value;
        return GestureDetector(
          onTap: ctrl.activateNearMe,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: active ? AppColors.primaryGradient : null,
              color: active ? null : AppColors.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: active ? AppColors.primary : AppColors.darkBorder),
            ),
            child: locating
                ? const Center(
                    child: SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 1.5, color: AppColors.primary),
                    ))
                : Icon(
                    active
                        ? Icons.my_location_rounded
                        : Icons.location_searching_rounded,
                    color: active ? Colors.white : AppColors.darkTextSecondary,
                    size: 20),
          ),
        );
      }),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => _showFilters(context, ctrl),
        child: Obx(() {
          final hasFilter = ctrl.filterMinPrice.value > 0 ||
              ctrl.filterMaxPrice.value < 10000 ||
              ctrl.sortBy.value != 'rating';
          return Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: hasFilter
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : AppColors.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: hasFilter ? AppColors.primary : AppColors.darkBorder)),
            child: Icon(Icons.tune_rounded,
                color: hasFilter
                    ? AppColors.primary
                    : AppColors.darkTextSecondary,
                size: 20),
          );
        }),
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
  final ArenaModel arena;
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
        // Thumbnail with distance badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.darkCardAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(sportIcon(arena.sport),
                  size: 36, color: AppColors.primary.withValues(alpha: 0.5))),
            ),
            Obx(() {
              final label = ctrl.distanceLabelFor(arena.id);
              if (label.isEmpty) return const SizedBox.shrink();
              return Positioned(
                bottom: -6, left: 4, right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(label,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 9,
                        fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              );
            }),
          ],
        ),
        const SizedBox(width: 14),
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
  late double _radius;

  @override
  void initState() {
    super.initState();
    _min    = widget.ctrl.filterMinPrice.value;
    _max    = widget.ctrl.filterMaxPrice.value;
    _sort   = widget.ctrl.sortBy.value;
    _radius = widget.ctrl.nearMeRadius.value;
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

      // ── Near Me radius (only visible when near me is active) ──────────────
      Obx(() {
        if (!widget.ctrl.isNearMeActive.value) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.radar_rounded, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            const Text('Search Radius', style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                fontWeight: FontWeight.w500, color: AppColors.darkTextPrimary)),
            const Spacer(),
            Text('${_radius.toInt()} km',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
          ]),
          Slider(
            value: _radius, min: 2, max: 50, divisions: 48,
            activeColor: AppColors.primary, inactiveColor: AppColors.darkBorder,
            onChanged: (v) => setState(() => _radius = v.roundToDouble()),
          ),
          const SizedBox(height: 8),
        ]);
      }),

      // ── Price range ───────────────────────────────────────────────────────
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
          widget.ctrl.setRadius(_radius);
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
