import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/constants/app_constants.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/widgets/app_rating_bar.dart';
import 'package:your_arena/shared/widgets/arena_image.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.darkCard,
        onRefresh: ctrl.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _HomeHeader(ctrl: ctrl)),
            SliverToBoxAdapter(child: _SportCategories(ctrl: ctrl)),
            SliverToBoxAdapter(child: _FeaturedSection(ctrl: ctrl)),
            SliverToBoxAdapter(child: _NearbyHeader(ctrl: ctrl)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: Obx(() {
                if (ctrl.isLoading.value) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary),
                      ),
                    ),
                  );
                }
                final list = ctrl.nearbyArenas;
                if (list.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text('No arenas available',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 14,
                                color: AppColors.darkTextHint)),
                      ),
                    ),
                  );
                }
                return SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _ArenaGridCard(arena: list[i], ctrl: ctrl),
                    childCount: list.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12,
                    mainAxisSpacing: 12, childAspectRatio: 0.75,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.ctrl});
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          children: [
            Row(
              children: [
                // City picker
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showCityPicker(context, ctrl),
                    child: Obx(() => Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 4),
                        Text(ctrl.selectedCity.value,
                          style: const TextStyle(
                            fontFamily: 'Poppins', fontSize: 16,
                            fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary,
                          )),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.darkTextHint, size: 18),
                      ],
                    )),
                  ),
                ),
                // Notifications
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.customerNotifications),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: const Icon(Icons.notifications_none_rounded,
                        color: AppColors.darkTextSecondary, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Find the best arenas\nnear you 🏏',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 22,
                  fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary, height: 1.3)),
            const SizedBox(height: 14),
            // Tappable search bar → navigates to search tab
            GestureDetector(
              onTap: () {
                // Switch to search tab via parent IndexedStack
                // Simple approach: navigate to trigger search focus
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.darkTextHint, size: 18),
                    SizedBox(width: 8),
                    Text('Search arenas, sports...', style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkTextHint,
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Near Me quick-access bar ────────────────────────────────
            Obx(() {
              final active = ctrl.isNearMeActive.value;
              final locating = ctrl.isLocating.value;
              return Row(children: [
                // Near Me toggle button
                Expanded(
                  child: GestureDetector(
                    onTap: ctrl.activateNearMe,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.primaryGradient : null,
                        color: active ? null : AppColors.darkCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active ? AppColors.primary : AppColors.darkBorder,
                        ),
                      ),
                      child: Row(children: [
                        if (locating)
                          const SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 1.5, color: AppColors.primary),
                          )
                        else
                          Icon(
                            active
                                ? Icons.my_location_rounded
                                : Icons.location_searching_rounded,
                            size: 15,
                            color: active ? Colors.white : AppColors.primary,
                          ),
                        const SizedBox(width: 6),
                        Text(
                          locating
                              ? 'Getting location...'
                              : active
                                  ? 'Near Me  ✓'
                                  : 'Near Me',
                          style: TextStyle(
                            fontFamily: 'Poppins', fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),

                // Radius selector (visible only when near me is active)
                if (active) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showRadiusSheet(context, ctrl),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.radar_rounded,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Obx(() => Text(
                          '${ctrl.nearMeRadius.value.toInt()} km',
                          style: const TextStyle(
                            fontFamily: 'Poppins', fontSize: 12,
                            fontWeight: FontWeight.w600, color: AppColors.primary,
                          ),
                        )),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 14, color: AppColors.darkTextHint),
                      ]),
                    ),
                  ),
                ],
              ]);
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showRadiusSheet(BuildContext context, HomeController ctrl) {
    const radii = [2.0, 5.0, 10.0, 15.0, 25.0, 50.0];
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(24, 20, 24,
            MediaQuery.of(context).padding.bottom + 24),
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 18),
          const Text('Search Radius', style: TextStyle(fontFamily: 'Poppins',
              fontSize: 18, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
          const SizedBox(height: 6),
          const Text('Show arenas within this distance from you',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextHint)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: radii.map((r) {
              return Obx(() {
                final selected = ctrl.nearMeRadius.value == r;
                return GestureDetector(
                  onTap: () { ctrl.setRadius(r); Get.back(); },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.primaryGradient : null,
                      color: selected ? null : AppColors.darkCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: selected ? AppColors.primary : AppColors.darkBorder),
                    ),
                    child: Text('${r.toInt()} km',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.darkTextSecondary,
                        )),
                  ),
                );
              });
            }).toList(),
          ),
        ]),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showCityPicker(BuildContext context, HomeController ctrl) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(24, 20, 24,
            MediaQuery.of(context).padding.bottom + 24),
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 18),
            const Text('Select City', style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, childAspectRatio: 2.5, crossAxisSpacing: 8, mainAxisSpacing: 8,
                ),
                itemCount: AppConstants.pakistanCities.length,
                itemBuilder: (_, i) {
                  final city = AppConstants.pakistanCities[i];
                  return Obx(() {
                    final selected = ctrl.selectedCity.value == city;
                    return GestureDetector(
                      onTap: () { ctrl.selectCity(city); Get.back(); },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.darkCard,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.darkBorder),
                        ),
                        child: Center(child: Text(city, style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 11,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? AppColors.darkBg : AppColors.darkTextSecondary,
                        ))),
                      ),
                    );
                  });
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// ── Sport categories ──────────────────────────────────────────────────────────

class _SportCategories extends StatelessWidget {
  const _SportCategories({required this.ctrl});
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
          final selected = ctrl.selectedSport.value == s;
          return GestureDetector(
            onTap: () => ctrl.selectSport(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.darkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? AppColors.primary : AppColors.darkBorder),
              ),
              child: Center(child: Text(s, style: TextStyle(
                fontFamily: 'Poppins', fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.darkBg : AppColors.darkTextSecondary,
              ))),
            ),
          );
        });
      },
    ),
  );
}

// ── Featured section ──────────────────────────────────────────────────────────

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.ctrl});
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Text('Featured Arenas', style: TextStyle(
          fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary,
        )),
      ),
      SizedBox(
        height: 200,
        child: Obx(() {
          final list = ctrl.featuredArenas;
          if (list.isEmpty) return const SizedBox.shrink();
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: list.length,
            itemBuilder: (_, i) => _FeaturedCard(arena: list[i], ctrl: ctrl),
          );
        }),
      ),
    ],
  );
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.arenaDetail, arguments: arena),
    child: Container(
      width: 260, height: 200,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCardAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Cover image (with sport-icon fallback)
          ArenaImage(
            arena: arena,
            height: 200,
            width: 260,
            borderRadius: BorderRadius.circular(16),
            iconSize: 72,
            iconOpacity: 0.15,
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xEE0A0F1E)],
                stops: [0.3, 1.0],
              ),
            ),
          ),
          // Info
          Positioned(
            bottom: 12, left: 12, right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(arena.name, maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                          fontWeight: FontWeight.w600, color: Colors.white))),
                    if (arena.isVerified)
                      const Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
                  ],
                ),
                Row(children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.darkTextHint, size: 11),
                  const SizedBox(width: 2),
                  Text('${arena.area}, ${arena.city}', style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 10, color: AppColors.darkTextHint)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(arena.sport, style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 9,
                      fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                  const Spacer(),
                  if (arena.hasDiscount)
                    Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('${arena.activeDiscountPercent}%OFF',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 8, fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    ),
                  if (arena.hasDiscount)
                    Text(CurrencyFormatter.format(arena.discountedMinPrice),
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                          fontWeight: FontWeight.w700, color: AppColors.accent))
                  else
                    Text(CurrencyFormatter.format(arena.pricePerHour),
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                          fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const Text('/hr', style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 10, color: AppColors.darkTextHint)),
                ]),
              ],
            ),
          ),
          // Favorite button
          Positioned(
            top: 10, right: 10,
            child: Obx(() {
              final fav = ctrl.isFavorite(arena.id);
              return GestureDetector(
                onTap: () => ctrl.toggleFavorite(arena.id),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.darkBg.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: fav ? Colors.red : Colors.white, size: 16),
                ),
              );
            }),
          ),
        ],
      ),
    ),
  );
}

// ── Nearby header ─────────────────────────────────────────────────────────────

class _NearbyHeader extends StatelessWidget {
  const _NearbyHeader({required this.ctrl});
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
    child: Obx(() {
      final nearMe = ctrl.isNearMeActive.value;
      return Row(
        children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nearMe ? 'Arenas Near You' : 'Nearby Arenas',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 16,
                  fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary,
                ),
              ),
              if (nearMe)
                Text(
                  'Within ${ctrl.nearMeRadius.value.toInt()} km radius',
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 11, color: AppColors.primary),
                ),
            ],
          )),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.favorites),
            child: const Row(children: [
              Icon(Icons.favorite_rounded, color: AppColors.accent, size: 14),
              SizedBox(width: 4),
              Text('Favorites', style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w500)),
            ]),
          ),
        ],
      );
    }),
  );
}

// ── Grid card ─────────────────────────────────────────────────────────────────

class _ArenaGridCard extends StatelessWidget {
  const _ArenaGridCard({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.arenaDetail, arguments: arena),
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area with optional distance badge
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ArenaImage(
                    arena: arena,
                    height: double.infinity,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    iconSize: 48,
                    iconOpacity: 0.3,
                  ),
                ),
                // Distance badge
                Obx(() {
                  final label = ctrl.distanceLabelFor(arena.id);
                  if (label.isEmpty) return const SizedBox.shrink();
                  return Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.darkBg.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4), width: 0.5),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.near_me_rounded,
                            size: 9, color: AppColors.primary),
                        const SizedBox(width: 3),
                        Text(label,
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            )),
                      ]),
                    ),
                  );
                }),
              ],
            ),
          ),
          // Info
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(arena.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                        fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                  const SizedBox(height: 2),
                  Text(arena.area, style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 10, color: AppColors.darkTextHint)),
                  const Spacer(),
                  Row(children: [
                    AppRatingBar.display(rating: arena.rating, size: 10, showLabel: true),
                    const Spacer(),
                    if (arena.hasDiscount)
                      Container(
                        margin: const EdgeInsets.only(right: 3),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text('${arena.activeDiscountPercent}%',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 7, fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      ),
                    Text(
                      CurrencyFormatter.format(arena.hasDiscount
                          ? arena.discountedMinPrice
                          : arena.pricePerHour),
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: arena.hasDiscount
                              ? AppColors.accent
                              : AppColors.primary)),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
