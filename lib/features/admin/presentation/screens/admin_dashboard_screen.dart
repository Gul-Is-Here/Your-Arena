import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Obx(() {
            final pending         = ctrl.pendingArenaCount;
            final pendingFeatured = ctrl.pendingFeaturedCount;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Header ──────────────────────────────────────────────────
                Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [kAdminAccent, kAdminAccentLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('A',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 18, fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Super Admin',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 18, fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary)),
                    Text('YourArena Control Center',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.darkTextHint)),
                  ]),
                  const Spacer(),
                  GestureDetector(
                    onTap: ctrl.logout,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: const Icon(Icons.logout_rounded,
                          color: AppColors.darkTextHint, size: 18),
                    ),
                  ),
                ]),

                const SizedBox(height: 20),

                // ── Pending featured alert ───────────────────────────────────
                if (pendingFeatured > 0)
                  GestureDetector(
                    onTap: ctrl.goToFeaturedRequests,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.workspace_premium_rounded,
                            color: Color(0xFFF59E0B), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$pendingFeatured featured request${pendingFeatured > 1 ? 's' : ''} awaiting payment review',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: Color(0xFFF59E0B)),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Color(0xFFF59E0B), size: 16),
                      ]),
                    ),
                  ),

                // ── Pending arena alert ──────────────────────────────────────
                if (pending > 0)
                  GestureDetector(
                    onTap: () {
                      ctrl.selectedTabIndex.value = 1;
                      ctrl.arenaStatusFilter.value = 'pending';
                    },
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.hourglass_top_rounded,
                            color: AppColors.warning, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$pending arena${pending > 1 ? 's' : ''} awaiting your approval',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppColors.warning),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            color: AppColors.warning, size: 16),
                      ]),
                    ),
                  ),

                // ── KPI grid ─────────────────────────────────────────────────
                _KpiGrid(ctrl: ctrl),

                const SizedBox(height: 24),

                // ── Revenue chart ─────────────────────────────────────────────
                _RevenueChart(data: ctrl.weeklyRevenue),

                const SizedBox(height: 24),

                // ── Quick actions ─────────────────────────────────────────────
                const Text('Quick Actions',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 15, fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary)),
                const SizedBox(height: 12),
                Row(children: [
                  _QuickAction(
                    icon: Icons.domain_verification_rounded,
                    label: 'Pending\nArenas',
                    count: pending,
                    color: AppColors.warning,
                    onTap: () {
                      ctrl.selectedTabIndex.value = 1;
                      ctrl.arenaStatusFilter.value = 'pending';
                    },
                  ),
                  const SizedBox(width: 10),
                  _QuickAction(
                    icon: Icons.people_rounded,
                    label: 'All\nOwners',
                    count: ctrl.owners.length,
                    color: kAdminAccentLight,
                    onTap: () => ctrl.selectedTabIndex.value = 2,
                  ),
                  const SizedBox(width: 10),
                  _QuickAction(
                    icon: Icons.calendar_month_rounded,
                    label: 'All\nBookings',
                    count: ctrl.bookings.length,
                    color: AppColors.info,
                    onTap: () => ctrl.selectedTabIndex.value = 3,
                  ),
                  const SizedBox(width: 10),
                  _QuickAction(
                    icon: Icons.settings_rounded,
                    label: 'Platform\nSettings',
                    count: null,
                    color: AppColors.darkTextSecondary,
                    onTap: () => ctrl.selectedTabIndex.value = 4,
                  ),
                ]),

                const SizedBox(height: 10),

                // ── Featured requests wide card ───────────────────────────────
                GestureDetector(
                  onTap: ctrl.goToFeaturedRequests,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFF59E0B).withValues(alpha: 0.12),
                          const Color(0xFFFBBF24).withValues(alpha: 0.04),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.25)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.workspace_premium_rounded,
                            color: Colors.black, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Featured Requests',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: AppColors.darkTextPrimary)),
                          Text(
                            pendingFeatured > 0
                                ? '$pendingFeatured pending payment review'
                                : 'Review owner boost requests',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 11,
                                color: pendingFeatured > 0
                                    ? const Color(0xFFF59E0B)
                                    : AppColors.darkTextHint),
                          ),
                        ]),
                      ),
                      if (pendingFeatured > 0)
                        Container(
                          width: 28, height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF59E0B),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('$pendingFeatured',
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black)),
                          ),
                        )
                      else
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.darkTextHint, size: 20),
                    ]),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Recent bookings ───────────────────────────────────────────
                Row(children: [
                  const Expanded(
                    child: Text('Recent Platform Bookings',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary)),
                  ),
                  GestureDetector(
                    onTap: () => ctrl.selectedTabIndex.value = 3,
                    child: const Text('View all',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 12, color: kAdminAccentLight)),
                  ),
                ]),
                const SizedBox(height: 10),
                ...mockBookings.take(5).map((b) => _RecentBookingTile(booking: b)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ── KPI Grid ──────────────────────────────────────────────────────────────────

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.ctrl});
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    final stats = mockAdminStats;
    return Column(children: [
      // Revenue — full width
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [kAdminAccent, kAdminAccentLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.account_balance_rounded,
                color: Colors.white70, size: 16),
            SizedBox(width: 6),
            Text('Total Platform Revenue',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: Colors.white70)),
          ]),
          const SizedBox(height: 8),
          Text(CurrencyFormatter.format(stats.totalPlatformRevenue),
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 28, fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(height: 4),
          const Text('All-time across platform',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: Colors.white60)),
        ]),
      ),

      const SizedBox(height: 10),

      Row(children: [
        Expanded(child: _KpiCard('Arenas', '${stats.activeArenas} active',
            Icons.stadium_rounded, AppColors.accent,
            sub: '${stats.pendingArenas} pending')),
        const SizedBox(width: 10),
        Expanded(child: _KpiCard('Owners', '${stats.totalOwners}',
            Icons.business_rounded, const Color(0xFF10B981))),
      ]),

      const SizedBox(height: 10),

      Row(children: [
        Expanded(child: _KpiCard('Customers', '${stats.totalCustomers}',
            Icons.people_alt_rounded, AppColors.info)),
        const SizedBox(width: 10),
        Expanded(child: _KpiCard('Bookings', '${stats.totalBookings}',
            Icons.calendar_month_rounded, AppColors.warning)),
      ]),
    ]);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(this.label, this.value, this.icon, this.color, {this.sub});
  final String label, value;
  final IconData icon;
  final Color color;
  final String? sub;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value,
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(label,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.darkTextHint)),
        if (sub != null)
          Text(sub!,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 10, color: AppColors.warning)),
      ]),
    ]),
  );
}

// ── Revenue Sparkline Chart ───────────────────────────────────────────────────

class _RevenueChart extends StatelessWidget {
  const _RevenueChart({required this.data});
  final List<double> data;

  @override
  Widget build(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.bar_chart_rounded, color: kAdminAccentLight, size: 18),
          const SizedBox(width: 8),
          const Text('Weekly Revenue',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary)),
          const Spacer(),
          Text(CurrencyFormatter.compact(data.fold(0.0, (a, b) => a + b)),
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: kAdminAccentLight)),
        ]),
        const SizedBox(height: 20),
        SizedBox(
          height: 110,
          child: CustomPaint(
            painter: _BarChartPainter(data: data),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: days.map((d) => Text(d,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 9, color: AppColors.darkTextHint))).toList(),
        ),
      ]),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.data});
  final List<double> data;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final maxVal = data.reduce(math.max);
    final barW   = size.width / (data.length * 1.5);
    final gap    = barW * 0.5;
    final today  = data.length - 1;

    for (int i = 0; i < data.length; i++) {
      final x = i * (barW + gap);
      final h = (data[i] / maxVal) * size.height;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - h, barW, h),
        const Radius.circular(6),
      );
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: i == today
              ? [kAdminAccentLight, kAdminAccent]
              : [kAdminAccentLight.withValues(alpha: 0.5),
                 kAdminAccent.withValues(alpha: 0.3)],
        ).createShader(Rect.fromLTWH(x, 0, barW, size.height));
      canvas.drawRRect(rect, paint);

      // Value label on tallest bar
      if (i == today) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${(data[i] / 1000).toStringAsFixed(0)}k',
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 9, color: Colors.white,
                fontWeight: FontWeight.w700),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas,
            Offset(x + barW / 2 - tp.width / 2, size.height - h - 14));
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Quick Action Tile ─────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final int? count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          if (count != null)
            Text('$count',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 15, fontWeight: FontWeight.w800, color: color)),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 9, color: color.withValues(alpha: 0.8))),
        ]),
      ),
    ),
  );
}

// ── Recent Booking Tile ───────────────────────────────────────────────────────

class _RecentBookingTile extends StatelessWidget {
  const _RecentBookingTile({required this.booking});
  final MockBooking booking;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (booking.status) {
      'confirmed'         => ('Confirmed',  AppColors.primary),
      'payment_submitted' => ('Pending',    AppColors.warning),
      'completed'         => ('Completed',  const Color(0xFF10B981)),
      'rejected'          => ('Rejected',   AppColors.error),
      'cancelled'         => ('Cancelled',  AppColors.darkTextHint),
      _                   => ('Unknown',    AppColors.darkTextHint),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: kAdminAccent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.receipt_long_rounded,
              color: kAdminAccentLight, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(booking.arena.name,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          Text('${booking.date.day}/${booking.date.month}/${booking.date.year}  '
              '${booking.courtNames}',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(CurrencyFormatter.format(booking.totalPrice),
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 10, color: color)),
        ]),
      ]),
    );
  }
}
