import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart' hide sportIcon, surfaceIcon; // mockReviews only
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_rating_bar.dart';

class ArenaDetailScreen extends StatefulWidget {
  const ArenaDetailScreen({super.key});

  @override
  State<ArenaDetailScreen> createState() => _ArenaDetailScreenState();
}

class _ArenaDetailScreenState extends State<ArenaDetailScreen> {
  late final ArenaModel _arena;
  late final HomeController _homeCtrl;
  late final BookingController _bookingCtrl;

  @override
  void initState() {
    super.initState();
    _arena       = Get.arguments as ArenaModel;
    _homeCtrl    = Get.find<HomeController>();
    _bookingCtrl = Get.find<BookingController>();
    // Reset court selection for this arena
    _bookingCtrl.enterArena(_arena);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero ────────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppColors.darkBg,
                leading: GestureDetector(
                  onTap: Get.back,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                actions: [
                  Obx(() => GestureDetector(
                    onTap: () => _homeCtrl.toggleFavorite(_arena.id),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.darkBg.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _homeCtrl.isFavorite(_arena.id)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _homeCtrl.isFavorite(_arena.id)
                            ? Colors.red
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                  )),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: AppColors.darkCardAlt,
                    child: Center(
                      child: Icon(
                        sportIcon(_arena.sport),
                        size: 100,
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Name + verified ─────────────────────────────────
                      Row(children: [
                        Expanded(
                          child: Text(_arena.name,
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkTextPrimary)),
                        ),
                        if (_arena.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                                mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.verified_rounded,
                                  color: AppColors.primary, size: 12),
                              SizedBox(width: 4),
                              Text('Verified',
                                style: TextStyle(fontFamily: 'Poppins',
                                    fontSize: 10, fontWeight: FontWeight.w600,
                                    color: AppColors.primary)),
                            ]),
                          ),
                      ]),
                      const SizedBox(height: 8),

                      // ── Address ─────────────────────────────────────────
                      Row(children: [
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.darkTextHint, size: 15),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(_arena.address,
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, color: AppColors.darkTextHint)),
                        ),
                      ]),
                      const SizedBox(height: 12),

                      // ── Rating + price range ─────────────────────────────
                      Row(children: [
                        AppRatingBar.display(
                          rating: _arena.rating, size: 14,
                          showLabel: true, reviewCount: _arena.reviewCount),
                        const Spacer(),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          if (_arena.hasDiscount) ...[
                            // Discount badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: AppColors.accentGradient,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('${_arena.activeDiscountPercent}% OFF',
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 10, fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                            ),
                            const SizedBox(height: 4),
                            // Strikethrough original
                            Text(_arena.priceRangeLabel,
                              style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 12,
                                color: AppColors.darkTextHint,
                                decoration: TextDecoration.lineThrough)),
                            // Discounted price
                            Text(_arena.discountedPriceRangeLabel,
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 17, fontWeight: FontWeight.w700,
                                  color: AppColors.accent)),
                          ] else
                            Text(_arena.priceRangeLabel,
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 17, fontWeight: FontWeight.w700,
                                  color: AppColors.primary)),
                          const Text('/hr per court',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 10, color: AppColors.darkTextHint)),
                        ]),
                      ]),

                      const SizedBox(height: 16),
                      const Divider(color: AppColors.darkBorder),
                      const SizedBox(height: 16),

                      // ── Quick stats ─────────────────────────────────────
                      Row(children: [
                        _Stat(
                          icon: sportIcon(_arena.sport),
                          label: _arena.sport,
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          icon: _arena.isIndoor
                              ? Icons.home_rounded
                              : Icons.wb_sunny_rounded,
                          label: _arena.isIndoor ? 'Indoor' : 'Outdoor',
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          icon: Icons.access_time_rounded,
                          label:
                              '${_arena.openHour}:00–${_arena.closeHour}:00',
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          icon: Icons.sports_rounded,
                          label: '${_arena.courts.length} Court(s)',
                        ),
                      ]),

                      const SizedBox(height: 24),

                      // ── Discount banner (if active) ──────────────────────
                      if (_arena.hasDiscount) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.3)),
                          ),
                          child: Row(children: [
                            const Icon(Icons.local_offer_rounded,
                                color: AppColors.accent, size: 16),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${_arena.activeDiscountPercent}% discount active! '
                                'Save ${CurrencyFormatter.format(_arena.savingPerHour)}/hr '
                                'on every court.',
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 12, fontWeight: FontWeight.w500,
                                    color: AppColors.accent),
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Courts section ───────────────────────────────────
                      const Text('Select Courts',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap to select one or more courts. Prices are per hour per court.',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 12, color: AppColors.darkTextHint),
                      ),
                      const SizedBox(height: 12),
                      ..._arena.courts.map((c) => _CourtCard(
                        court: c,
                        bookingCtrl: _bookingCtrl,
                      )),

                      const SizedBox(height: 20),

                      // ── Description ─────────────────────────────────────
                      const Text('About',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 8),
                      Text(_arena.description,
                        style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 13,
                          color: AppColors.darkTextSecondary, height: 1.6,
                        )),

                      const SizedBox(height: 20),

                      // ── Arena facilities ────────────────────────────────
                      const Text('Arena Facilities',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _arena.facilities
                            .map((f) => _FacilityChip(label: f))
                            .toList(),
                      ),

                      const SizedBox(height: 20),

                      // ── Owner info ──────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.darkCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.darkBorder, width: 0.5),
                        ),
                        child: Row(children: [
                          Container(
                            width: 44, height: 44,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                _arena.ownerName[0].toUpperCase(),
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 18, fontWeight: FontWeight.w700,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Arena Owner',
                                  style: TextStyle(fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: AppColors.darkTextHint)),
                                Text(_arena.ownerName,
                                  style: const TextStyle(fontFamily: 'Poppins',
                                      fontSize: 14, fontWeight: FontWeight.w600,
                                      color: AppColors.darkTextPrimary)),
                              ]),
                        ]),
                      ),

                      const SizedBox(height: 20),

                      // ── Reviews preview ─────────────────────────────────
                      Row(children: [
                        const Expanded(
                          child: Text('Reviews',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 16, fontWeight: FontWeight.w600,
                                color: AppColors.darkTextPrimary)),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(
                              AppRoutes.allReviews, arguments: _arena),
                          child: const Text('See All',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, color: AppColors.primary,
                                fontWeight: FontWeight.w500)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      ...mockReviews.take(2).map((r) => _ReviewTile(review: r)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Sticky CTA bar ──────────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Obx(() {
              final count = _bookingCtrl.selectedCourts.length;
              final rate  = _bookingCtrl.totalHourlyRate;
              final hasSelection = count > 0;

              return Container(
                padding: EdgeInsets.fromLTRB(
                    16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
                decoration: const BoxDecoration(
                  color: AppColors.darkNavBar,
                  border: Border(
                      top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
                ),
                child: Row(children: [
                  // Left: selection summary
                  if (hasSelection) ...[
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        '$count court${count > 1 ? 's' : ''} selected',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.darkTextHint),
                      ),
                      Text(
                        '${CurrencyFormatter.format(rate)}/hr',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                    ]),
                    const SizedBox(width: 16),
                  ] else ...[
                    Expanded(
                      child: Text(
                        'Select at least one court to continue',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 12, color: AppColors.darkTextHint),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (hasSelection)
                    Expanded(
                      child: AppButton(
                        label: 'Book $count Court${count > 1 ? 's' : ''}',
                        onTap: _bookingCtrl.proceedToSlotSelection,
                        icon: Icons.arrow_forward_rounded,
                      ),
                    ),
                ]),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Court Card
// ─────────────────────────────────────────────────────────────────────────────

class _CourtCard extends StatelessWidget {
  const _CourtCard({required this.court, required this.bookingCtrl});
  final CourtModel court;
  final BookingController bookingCtrl;

  @override
  Widget build(BuildContext context) => Obx(() {
    final selected = bookingCtrl.isCourtSelected(court.id);
    return GestureDetector(
      onTap: () => bookingCtrl.toggleCourt(court),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.darkBorder,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(children: [
                // Sport icon bg
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: (selected ? AppColors.primary : AppColors.darkCardAlt)
                        .withValues(alpha: selected ? 0.18 : 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(sportIcon(court.sport),
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(court.name,
                      style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: AppColors.darkTextPrimary)),
                    Row(children: [
                      _CourtChip(label: court.sport),
                      const SizedBox(width: 6),
                      _CourtChip(
                          label: court.isIndoor ? 'Indoor' : 'Outdoor',
                          color: court.isIndoor
                              ? const Color(0xFF3B82F6)
                              : const Color(0xFFF59E0B)),
                    ]),
                  ]),
                ),
                // Price + checkbox
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(CurrencyFormatter.format(court.pricePerHour),
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 15, fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
                  const Text('/hr', style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 10, color: AppColors.darkTextHint)),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 22, height: 22,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.darkBorder,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 14)
                        : null,
                  ),
                ]),
              ]),
            ),

            // Divider
            const Divider(
                height: 1, color: AppColors.darkBorder, thickness: 0.5),

            // Stats row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(children: [
                _StatPill(
                    icon: surfaceIcon(court.surface), label: court.surface),
                if (court.capacity > 0) ...[
                  const SizedBox(width: 8),
                  _StatPill(
                      icon: Icons.people_rounded,
                      label: '${court.capacity} players'),
                ],
                if (court.dimensions.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _StatPill(
                      icon: Icons.straighten_rounded,
                      label: court.dimensions),
                ],
              ]),
            ),

            // Features
            if (court.courtFeatures.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Wrap(
                  spacing: 6, runSpacing: 6,
                  children: court.courtFeatures
                      .map((f) => _FeatureChip(label: f))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Small helpers
// ─────────────────────────────────────────────────────────────────────────────

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(height: 4),
        Text(label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 9,
              color: AppColors.darkTextSecondary,
              fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ]),
    ),
  );
}

class _CourtChip extends StatelessWidget {
  const _CourtChip({required this.label, this.color = AppColors.primary});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label,
      style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
          fontWeight: FontWeight.w600, color: color)),
  );
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: AppColors.darkTextHint),
      const SizedBox(width: 4),
      Text(label,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
            color: AppColors.darkTextSecondary)),
    ],
  );
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.darkCardAlt,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.check_rounded, color: AppColors.primary, size: 10),
      const SizedBox(width: 4),
      Text(label,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 10,
            color: AppColors.darkTextSecondary)),
    ]),
  );
}

class _FacilityChip extends StatelessWidget {
  const _FacilityChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.darkBorder),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.check_circle_rounded,
          color: AppColors.primary, size: 13),
      const SizedBox(width: 5),
      Text(label,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
            color: AppColors.darkTextSecondary)),
    ]),
  );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final MockReview review;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 32, height: 32,
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient, shape: BoxShape.circle),
          child: Center(
            child: Text(review.userInitials,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                  fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(review.userName,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
            AppRatingBar.display(
                rating: review.rating, size: 11, showLabel: false),
          ]),
        ),
        Text(
          '${review.date.day}/${review.date.month}/${review.date.year}',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 10, color: AppColors.darkTextHint),
        ),
      ]),
      const SizedBox(height: 8),
      Text(review.comment,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
            color: AppColors.darkTextSecondary, height: 1.5)),
    ]),
  );
}
