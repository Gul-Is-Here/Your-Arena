import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/booking_model.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Obx(() {
          final owner = ctrl.owner.value;
          return CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(owner.initials,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good ${_greeting()}, ${owner.name.split(' ').first}!',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: AppColors.darkTextPrimary)),
                        Text('${ctrl.ownArenas.where((a) => a.status == 'active').length} active arena(s)',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, color: AppColors.darkTextHint)),
                      ],
                    )),
                    // Notification bell
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: const Icon(Icons.notifications_rounded,
                          color: AppColors.darkTextSecondary, size: 20),
                    ),
                  ]),
                ),
              ),

              // ── Pending approvals alert ───────────────────────────────────
              if (ctrl.pendingCount > 0)
                SliverToBoxAdapter(
                  child: GestureDetector(
                    onTap: () => ctrl.selectedTabIndex.value = 1,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4)),
                      ),
                      child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.pending_actions_rounded,
                              color: AppColors.warning, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${ctrl.pendingCount} payment(s) awaiting approval',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 13, fontWeight: FontWeight.w600,
                                  color: AppColors.warning)),
                            const Text('Tap to review and approve',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 11, color: AppColors.darkTextHint)),
                          ],
                        )),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            color: AppColors.warning, size: 14),
                      ]),
                    ),
                  ),
                ),

              // ── KPI Cards ─────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Column(children: [
                    Row(children: [
                      _KpiCard(
                        label: "Today's Revenue",
                        value: CurrencyFormatter.compact(ctrl.totalEarnings),
                        icon: Icons.payments_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      _KpiCard(
                        label: 'Total Bookings',
                        value: '${ctrl.allOwnerBookings.length}',
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.accent,
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      _KpiCard(
                        label: 'Confirmed (Month)',
                        value: '${ctrl.confirmedThisMonth}',
                        icon: Icons.check_circle_rounded,
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(width: 12),
                      _KpiCard(
                        label: 'Pending Payments',
                        value: '${ctrl.pendingCount}',
                        icon: Icons.hourglass_top_rounded,
                        color: AppColors.warning,
                      ),
                    ]),
                  ]),
                ),
              ),

              // ── My Arenas ──────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
                  child: Row(children: [
                    const Expanded(
                      child: Text('My Arenas',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary)),
                    ),
                    GestureDetector(
                      onTap: () => ctrl.selectedTabIndex.value = 2,
                      child: const Text('See All',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 13, color: AppColors.accent,
                            fontWeight: FontWeight.w500)),
                    ),
                  ]),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _ArenaCard(arena: ctrl.ownArenas[i]),
                  childCount: ctrl.ownArenas.length,
                ),
              ),

              // ── Recent bookings ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
                  child: Row(children: [
                    const Expanded(
                      child: Text('Recent Bookings',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary)),
                    ),
                    GestureDetector(
                      onTap: () => ctrl.selectedTabIndex.value = 1,
                      child: const Text('See All',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 13, color: AppColors.accent,
                            fontWeight: FontWeight.w500)),
                    ),
                  ]),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final b = ctrl.allOwnerBookings[i];
                    return _BookingRow(booking: b);
                  },
                  childCount: ctrl.allOwnerBookings.length.clamp(0, 5),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        }),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  KPI Card
// ─────────────────────────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 12),
        Text(value,
          style: TextStyle(fontFamily: 'Poppins', fontSize: 22,
              fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
              color: AppColors.darkTextHint)),
      ]),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Arena Card
// ─────────────────────────────────────────────────────────────────────────────

class _ArenaCard extends StatelessWidget {
  const _ArenaCard({required this.arena});
  final ArenaModel arena;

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
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(sportIcon(arena.sport), color: AppColors.primary, size: 24),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(arena.name,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
        Text('${arena.area} · ${arena.courts.length} court(s)',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 11, color: AppColors.darkTextHint)),
      ])),
      _StatusBadge(status: arena.status),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Booking Row
// ─────────────────────────────────────────────────────────────────────────────

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.booking});
  final BookingModel booking;

  String _fmt(TimeOfDay t) {
    final h      = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$h:${t.minute.toString().padLeft(2, '0')} $suffix';
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Row(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(booking.arenaName,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 12, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
        Text(booking.courtNames,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 11, color: AppColors.darkTextHint)),
        Text(
          '${booking.date.day}/${booking.date.month}/${booking.date.year}  '
          '${_fmt(booking.startTimeOfDay)}–${_fmt(booking.endTimeOfDay)}',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 10, color: AppColors.darkTextHint)),
      ]),
      const Spacer(),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        _StatusBadge(status: booking.status),
        const SizedBox(height: 4),
        Text(CurrencyFormatter.format(booking.totalPrice),
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, fontWeight: FontWeight.w700,
              color: AppColors.primary)),
      ]),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Status Badge (reusable across owner screens)
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _resolve(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
            fontWeight: FontWeight.w600, color: color)),
    );
  }

  (String, Color) _resolve(String s) {
    switch (s) {
      case 'active':             return ('Active',   AppColors.primary);
      case 'pending':            return ('Pending',  AppColors.warning);
      case 'suspended':          return ('Suspended',AppColors.error);
      case 'confirmed':          return ('Confirmed',AppColors.primary);
      case 'payment_submitted':  return ('Awaiting Approval', AppColors.warning);
      case 'completed':          return ('Completed',const Color(0xFF10B981));
      case 'cancelled':          return ('Cancelled',AppColors.darkTextHint);
      case 'rejected':           return ('Rejected', AppColors.error);
      default:                   return ('Pending',  AppColors.warning);
    }
  }
}
