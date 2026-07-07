import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/booking_model.dart';
import 'package:your_arena/shared/models/court_model.dart';

/// Single-arena detail view for owners.
/// Shows stats, courts list, and edit/manage options.
class OwnerArenaDetailScreen extends StatelessWidget {
  const OwnerArenaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arena = Get.arguments as ArenaModel;
    final ctrl  = Get.find<OwnerController>();

    // Per-arena booking data
    final arenaBookings = ctrl.allOwnerBookings
        .where((b) => b.arenaId == arena.id)
        .toList();
    final arenaRevenue = arenaBookings
        .where((b) => b.status == 'confirmed' || b.status == 'completed')
        .fold(0.0, (sum, b) => sum + b.totalPrice);

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        slivers: [
          // ── App bar with hero banner ────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.darkBg,
            leading: GestureDetector(
              onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded),
            ),
            actions: [
              // Edit button
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.arenaEdit, arguments: arena),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.edit_rounded, color: AppColors.accent, size: 14),
                    SizedBox(width: 4),
                    Text('Edit', style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: AppColors.accent)),
                  ]),
                ),
              ),
              // Status badge
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: _StatusBadge(status: arena.status),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.darkNavBar, AppColors.darkCard],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(children: [
                  Center(child: Icon(sportIcon(arena.sport),
                      size: 96,
                      color: AppColors.accent.withValues(alpha: 0.12))),
                  Positioned(
                    bottom: 16, left: 16, right: 16,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(arena.name,
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 20, fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary)),
                      Text('${arena.area}, ${arena.city}',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 13, color: AppColors.darkTextHint)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),

          // ── Pending warning ─────────────────────────────────────────────────
          if (arena.status == 'pending')
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: const Row(children: [
                  Icon(Icons.hourglass_top_rounded,
                      color: AppColors.warning, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text(
                    'This arena is awaiting admin approval (typically within 24 hours).',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, color: AppColors.warning),
                  )),
                ]),
              ),
            ),

          // ── KPI strip ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(children: [
                _KpiTile(
                  icon: Icons.book_online_rounded,
                  label: 'Bookings',
                  value: '${arenaBookings.length}',
                  color: AppColors.accent,
                ),
                _KpiTile(
                  icon: Icons.payments_rounded,
                  label: 'Revenue',
                  value: CurrencyFormatter.compact(arenaRevenue),
                  color: AppColors.primary,
                ),
                _KpiTile(
                  icon: Icons.star_rounded,
                  label: 'Rating',
                  value: arena.rating > 0
                      ? arena.rating.toStringAsFixed(1)
                      : 'New',
                  color: const Color(0xFFF59E0B),
                ),
                _KpiTile(
                  icon: Icons.sports_rounded,
                  label: 'Courts',
                  value: '${arena.courts.length}',
                  color: const Color(0xFF8B5CF6),
                ),
              ]),
            ),
          ),

          // ── Section: Promotions & Discount ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Promotions & Discount',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 16, fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary)),
                const SizedBox(height: 6),
                const Text(
                  'Apply a % discount — customers see the lower price immediately.',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: AppColors.darkTextHint)),
                const SizedBox(height: 14),
                Obx(() {
                  final current = ctrl.getArenaDiscount(arena.id);
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Active banner
                    if (current > 0)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(children: [
                          const Icon(Icons.local_offer_rounded,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$current% discount is LIVE — customers see discounted prices',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: Colors.white),
                            ),
                          ),
                        ]),
                      ),
                    // Chip row
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final pct in [0, 5, 10, 15, 20, 25, 30])
                        _DiscountChip(
                          label: pct == 0 ? 'Off' : '$pct%',
                          selected: current == pct,
                          isOff: pct == 0,
                          onTap: () => ctrl.setArenaDiscount(arena.id, pct),
                        ),
                    ]),
                    // Savings preview
                    if (current > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Min price: ${CurrencyFormatter.format(arena.minPrice)}/hr  →  '
                        '${CurrencyFormatter.format(arena.minPrice * (1 - current / 100))}/hr  '
                        '(save ${CurrencyFormatter.format(arena.minPrice * current / 100)}/hr)',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.darkTextSecondary),
                      ),
                    ],
                  ]);
                }),
              ]),
            ),
          ),

          // ── Section: Boost / Featured ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _FeaturedSection(arena: arena, ctrl: ctrl),
            ),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Divider(color: AppColors.darkBorder),
            ),
          ),

          // ── Section: Courts ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(children: [
                const Expanded(
                  child: Text('Courts',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 16, fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary)),
                ),
                if (arena.status == 'active')
                  GestureDetector(
                    onTap: () => Get.toNamed(
                        AppRoutes.ownerBookingDetail, // placeholder — no court form route yet
                        arguments: arena),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.accent),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.add_rounded,
                            color: AppColors.accent, size: 14),
                        SizedBox(width: 4),
                        Text('Add Court',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: AppColors.accent)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _CourtTile(court: arena.courts[i]),
              childCount: arena.courts.length,
            ),
          ),

          // ── Section: Recent bookings ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: const Text('Recent Bookings',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 16, fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary)),
            ),
          ),

          if (arenaBookings.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Text('No bookings yet',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: AppColors.darkTextHint)),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final b = arenaBookings[i];
                  return Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.darkBorder, width: 0.5),
                    ),
                    child: Row(children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(b.courtNames,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: AppColors.darkTextPrimary)),
                        Text(
                          '${b.date.day}/${b.date.month}/${b.date.year}  '
                          '${_fmtTime(b.startTimeOfDay)}',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 11, color: AppColors.darkTextHint)),
                      ]),
                      const Spacer(),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(CurrencyFormatter.format(b.totalPrice),
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 13, fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                        _SmallStatusBadge(status: b.status),
                      ]),
                    ]),
                  );
                },
                childCount: arenaBookings.take(8).length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────────────────────────

String _fmtTime(TimeOfDay t) {
  final h      = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$h:${t.minute.toString().padLeft(2, '0')} $suffix';
}

// ─────────────────────────────────────────────────────────────────────────────
//  Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon, required this.label,
    required this.value, required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 6),
        Text(value,
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        Text(label,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 9, color: AppColors.darkTextHint)),
      ]),
    ),
  );
}

class _CourtTile extends StatelessWidget {
  const _CourtTile({required this.court});
  final CourtModel court;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Row(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(sportIcon(court.sport), color: AppColors.primary, size: 22),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(court.name,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
        Row(children: [
          _chip(court.sport, AppColors.accent),
          const SizedBox(width: 6),
          _chip(court.surface, AppColors.darkTextHint),
          const SizedBox(width: 6),
          _chip(court.isIndoor ? 'Indoor' : 'Outdoor', AppColors.primary),
        ]),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(CurrencyFormatter.format(court.pricePerHour),
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 14, fontWeight: FontWeight.w700,
              color: AppColors.primary)),
        const Text('/hr',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 10, color: AppColors.darkTextHint)),
      ]),
    ]),
  );

  Widget _chip(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(text,
      style: TextStyle(fontFamily: 'Poppins',
          fontSize: 9, fontWeight: FontWeight.w600, color: color)),
  );
}

class _DiscountChip extends StatelessWidget {
  const _DiscountChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.isOff = false,
  });
  final String label;
  final bool selected;
  final bool isOff;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = isOff ? AppColors.error : AppColors.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected && !isOff ? AppColors.accentGradient : null,
          color: selected
              ? (isOff
                  ? AppColors.error.withValues(alpha: 0.15)
                  : null)
              : AppColors.darkCard,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? accent : AppColors.darkBorder,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Text(label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? (isOff ? AppColors.error : Colors.white)
                : AppColors.darkTextSecondary,
          )),
      ),
    );
  }
}

// ── Featured section ──────────────────────────────────────────────────────────

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.arena, required this.ctrl});
  final ArenaModel       arena;
  final OwnerController  ctrl;

  @override
  Widget build(BuildContext context) {
    final isFeatured = arena.isFeatured;
    final pending    = ctrl.pendingFeaturedRequest(arena.id);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.bolt_rounded,
            color: Color(0xFFF59E0B), size: 18),
        const SizedBox(width: 6),
        const Expanded(
          child: Text('Featured Placement',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 16, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
        ),
        if (!isFeatured && pending == null && arena.status == 'active')
          GestureDetector(
            onTap: () => ctrl.goToFeatureArena(arena),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEF9D0D)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Boost Arena',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
      ]),
      const SizedBox(height: 10),

      if (isFeatured) ...[
        // Active featured banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF59E0B).withValues(alpha: 0.2),
                const Color(0xFFF59E0B).withValues(alpha: 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
          ),
          child: Row(children: [
            const Text('⭐', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Your arena is FEATURED',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: Color(0xFFF59E0B))),
              Text(
                '${arena.featuredDaysLeft} day(s) remaining — '
                'Expires ${_fmtDate(arena.featuredUntil!)}',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextSecondary),
              ),
            ])),
            GestureDetector(
              onTap: () => ctrl.goToFeatureArena(arena),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                ),
                child: const Text('Extend',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, fontWeight: FontWeight.w700,
                        color: Color(0xFFF59E0B))),
              ),
            ),
          ]),
        ),
      ] else if (pending != null) ...[
        // Pending request banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.hourglass_top_rounded,
                color: AppColors.warning, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Featured request pending',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppColors.warning)),
              Text(
                '${pending.durationDays} days — '
                'PKR ${pending.amount.toStringAsFixed(0)}  '
                '• Admin reviewing payment',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextSecondary),
              ),
            ])),
          ]),
        ),
      ] else ...[
        // Call to action when not featured
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.darkBorder, width: 0.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Text(
              'Get more bookings by appearing at the top of all search results '
              'with a "Featured" badge.',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 10),
            Row(children: [
              _PricePill('3d', 'PKR 1K'),
              _PricePill('7d', 'PKR 1.8K'),
              _PricePill('15d', 'PKR 3.5K'),
              _PricePill('30d', 'PKR 7K'),
            ]),
            const SizedBox(height: 12),
            if (arena.status == 'active')
              GestureDetector(
                onTap: () => ctrl.goToFeatureArena(arena),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEF9D0D)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Icon(Icons.bolt_rounded,
                        color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text('Boost This Arena',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ]),
                ),
              )
            else
              const Text(
                'Arena must be active to enable featured placement.',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextHint),
              ),
          ]),
        ),
      ],
    ]);
  }

  String _fmtDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';
}

class _PricePill extends StatelessWidget {
  const _PricePill(this.days, this.price);
  final String days, price;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
      ),
      child: Text('$days · $price',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 10, fontWeight: FontWeight.w600,
              color: Color(0xFFF59E0B))),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'active'    => ('Active',    AppColors.primary),
      'pending'   => ('Pending',   AppColors.warning),
      'suspended' => ('Suspended', AppColors.error),
      _           => ('Unknown',   AppColors.darkTextHint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
        style: TextStyle(fontFamily: 'Poppins',
            fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _SmallStatusBadge extends StatelessWidget {
  const _SmallStatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'confirmed'         => ('Confirmed',   AppColors.primary),
      'payment_submitted' => ('Awaiting',    AppColors.warning),
      'completed'         => ('Completed',   const Color(0xFF10B981)),
      'rejected'          => ('Rejected',    AppColors.error),
      'cancelled'         => ('Cancelled',   AppColors.darkTextHint),
      _                   => ('Pending',     AppColors.darkTextHint),
    };
    return Text(label,
      style: TextStyle(fontFamily: 'Poppins',
          fontSize: 10, color: color));
  }
}
