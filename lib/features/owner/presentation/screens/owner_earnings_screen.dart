import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';

class OwnerEarningsScreen extends StatelessWidget {
  const OwnerEarningsScreen({super.key});

  static const _tabs = [('week', 'Week'), ('month', 'Month'), ('year', 'Year')];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Earnings'),
      ),
      body: Obx(() {
        final totalEarnings = ctrl.totalEarnings;
        final byArena = ctrl.earningsByArena;
        final maxBar = byArena.values.isEmpty
            ? 1.0
            : byArena.values.reduce((a, b) => a > b ? a : b);

        final chartData = ctrl.earningsRange.value == 'week'
            ? ctrl.weeklyRevenue
            : ctrl.earningsRange.value == 'month'
                ? ctrl.monthlyRevenue.take(4).toList()
                : ctrl.monthlyRevenue;

        final chartLabels = ctrl.earningsRange.value == 'week'
            ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
            : ctrl.earningsRange.value == 'month'
                ? ['W1', 'W2', 'W3', 'W4']
                : ['Jan','Feb','Mar','Apr','May','Jun',
                   'Jul','Aug','Sep','Oct','Nov','Dec'];

        final chartMax = chartData.reduce((a, b) => a > b ? a : b);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Total earnings hero ─────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF00A07A)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Earnings',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 6),
                Text(CurrencyFormatter.format(totalEarnings),
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 30, fontWeight: FontWeight.w800,
                      color: Colors.white)),
                const SizedBox(height: 12),
                Row(children: [
                  _StatPill('${ctrl.allOwnerBookings.length} Bookings',
                      Icons.book_online_rounded),
                  const SizedBox(width: 10),
                  _StatPill('${ctrl.confirmedThisMonth} This Month',
                      Icons.calendar_today_rounded),
                ]),
              ]),
            ),

            const SizedBox(height: 24),

            // ── Time range toggle ───────────────────────────────────────────
            Row(children: [
              const Expanded(
                child: Text('Revenue Trend',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 15, fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary)),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: _tabs.map((t) {
                  final selected = ctrl.earningsRange.value == t.$1;
                  return GestureDetector(
                    onTap: () => ctrl.earningsRange.value = t.$1,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(t.$2,
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.darkTextHint)),
                    ),
                  );
                }).toList()),
              ),
            ]),

            const SizedBox(height: 16),

            // ── Bar chart ───────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorder, width: 0.5),
              ),
              child: _BarChart(
                data: chartData,
                labels: chartLabels,
                max: chartMax,
              ),
            ),

            const SizedBox(height: 24),

            // ── Per-arena breakdown ─────────────────────────────────────────
            const Text('By Arena',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 15, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
            const SizedBox(height: 12),

            if (byArena.isEmpty)
              const Text('No confirmed bookings yet.',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, color: AppColors.darkTextHint))
            else
              ...byArena.entries.map((e) => _ArenaEarningsRow(
                arenaName: e.key,
                amount: e.value,
                total: totalEarnings,
                maxBar: maxBar,
              )),

            const SizedBox(height: 24),

            // ── Payout section (mock) ───────────────────────────────────────
            const Text('Payout History',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 15, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
            const SizedBox(height: 12),

            ..._mockPayouts.map((p) => _PayoutRow(
              amount: p['amount'] as double,
              date: p['date'] as String,
              ref: p['ref'] as String,
            )),

            const SizedBox(height: 32),
          ]),
        );
      }),
    );
  }

  static final _mockPayouts = [
    {'amount': 85000.0, 'date': '10 Jun 2026', 'ref': 'PAY-2026-0610'},
    {'amount': 112000.0, 'date': '10 May 2026', 'ref': 'PAY-2026-0510'},
    {'amount': 94500.0, 'date': '10 Apr 2026', 'ref': 'PAY-2026-0410'},
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
//  _BarChart: minimal custom painter bar chart
// ─────────────────────────────────────────────────────────────────────────────

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.data, required this.labels, required this.max,
  });
  final List<double> data;
  final List<String> labels;
  final double max;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 160,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(data.length, (i) {
        final pct = max > 0 ? data[i] / max : 0.0;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Value label on tallest bars only
                if (pct > 0.7)
                  Text(CurrencyFormatter.compact(data[i]).replaceAll('PKR ', ''),
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 8, color: AppColors.primary)),
                const SizedBox(height: 3),
                // Bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  height: 120 * pct,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.5)],
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 9, color: AppColors.darkTextHint)),
              ],
            ),
          ),
        );
      }),
    ),
  );
}

class _ArenaEarningsRow extends StatelessWidget {
  const _ArenaEarningsRow({
    required this.arenaName, required this.amount,
    required this.total, required this.maxBar,
  });
  final String arenaName;
  final double amount;
  final double total;
  final double maxBar;

  @override
  Widget build(BuildContext context) {
    final pct = maxBar > 0 ? amount / maxBar : 0.0;
    final sharePct = total > 0 ? (amount / total * 100).round() : 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(arenaName,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary))),
          Text(CurrencyFormatter.format(amount),
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 13, fontWeight: FontWeight.w700,
                color: AppColors.primary)),
          const SizedBox(width: 8),
          Text('$sharePct%',
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.darkTextHint)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 5,
            backgroundColor: AppColors.darkCardAlt,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ]),
    );
  }
}

class _PayoutRow extends StatelessWidget {
  const _PayoutRow({
    required this.amount, required this.date, required this.ref,
  });
  final double amount;
  final String date;
  final String ref;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.account_balance_rounded,
            color: AppColors.primary, size: 18),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ref,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 12, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
        Text(date,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 11, color: AppColors.darkTextHint)),
      ]),
      const Spacer(),
      Text(CurrencyFormatter.format(amount),
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 14, fontWeight: FontWeight.w700,
            color: AppColors.primary)),
    ]),
  );
}

class _StatPill extends StatelessWidget {
  const _StatPill(this.label, this.icon);
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: Colors.white),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500)),
    ]),
  );
}
