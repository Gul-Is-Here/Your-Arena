import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class BookingSummaryScreen extends StatelessWidget {
  const BookingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl  = Get.find<BookingController>();
    final arena = ctrl.selectedArena.value!;
    final date  = ctrl.selectedDate.value!;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        title: const Text('Booking Summary'),
        backgroundColor: AppColors.darkBg,
        leading: GestureDetector(
            onTap: Get.back,
            child: const Icon(Icons.arrow_back_rounded)),
      ),
      body: Obx(() {
        final slots  = ctrl.selectedSlots;
        final courts = ctrl.selectedCourts;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // ── Arena card ───────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.darkBorder, width: 0.5),
                    ),
                    child: Row(children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(sportIcon(arena.sport),
                            color: AppColors.primary, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(arena.name,
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 15, fontWeight: FontWeight.w600,
                                color: AppColors.darkTextPrimary)),
                          Text('${arena.area}, ${arena.city}',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 12, color: AppColors.darkTextHint)),
                        ]),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  // ── Booking details ─────────────────────────────────────
                  _SectionTitle('Booking Details'),
                  const SizedBox(height: 10),
                  _InfoCard(children: [
                    _DetailRow('Date',
                        '${date.day}/${date.month}/${date.year}'),
                    const SizedBox(height: 12),
                    _DetailRow('Time Slots', _formatSlots(slots)),
                    const SizedBox(height: 12),
                    _DetailRow('Duration', '${slots.length} hour(s)'),
                    const SizedBox(height: 12),
                    _DetailRow('Courts Booked',
                        courts.map((c) => c.name).join(', ')),
                    const SizedBox(height: 12),
                    _DetailRow('Sport(s)',
                        courts.map((c) => c.sport).toSet().join(' · ')),
                  ]),

                  const SizedBox(height: 20),

                  // ── Price breakdown ─────────────────────────────────────
                  _SectionTitle('Price Breakdown'),
                  const SizedBox(height: 10),
                  _InfoCard(children: [
                    // Per-court rows
                    ...courts.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        // Court label with sport icon
                        Icon(sportIcon(c.sport),
                            size: 14, color: AppColors.darkTextHint),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(c.name,
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, color: AppColors.darkTextHint)),
                        ),
                        Text(
                          '${CurrencyFormatter.format(c.pricePerHour)} × ${slots.length}h',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextSecondary),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 80,
                          child: Text(
                            CurrencyFormatter.format(
                                c.pricePerHour * slots.length),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppColors.darkTextPrimary),
                          ),
                        ),
                      ]),
                    )),

                    const Divider(color: AppColors.darkBorder),
                    const SizedBox(height: 8),

                    // Subtotal (pre-discount)
                    if (ctrl.discountPercent > 0) ...[
                      _DetailRow(
                        'Subtotal',
                        CurrencyFormatter.format(ctrl.totalAmount),
                        valueColor: AppColors.darkTextSecondary,
                      ),
                      const SizedBox(height: 8),
                      // Discount row
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('${ctrl.discountPercent}% OFF',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 10, fontWeight: FontWeight.w700,
                                color: Color(0xFF10B981))),
                        ),
                        const SizedBox(width: 8),
                        const Text('Discount applied',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 13, color: AppColors.darkTextHint)),
                        const Spacer(),
                        Text(
                          '– ${CurrencyFormatter.format(ctrl.discountAmount)}',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981)),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      const Divider(color: AppColors.darkBorder),
                      const SizedBox(height: 8),
                    ],

                    // Total (post-discount)
                    _DetailRow(
                      'Total Amount',
                      CurrencyFormatter.format(ctrl.discountedTotalAmount),
                      valueColor: AppColors.darkTextPrimary,
                      bold: true,
                    ),

                    const SizedBox(height: 12),

                    // Advance highlight
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.info_outline_rounded,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Text('Pay 40% Advance Now',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                            Text(
                              '${CurrencyFormatter.format(ctrl.discountedTotalAmount * 0.4)} via JazzCash to owner',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: AppColors.darkTextSecondary),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                  ]),

                  const SizedBox(height: 20),

                  // ── Cancellation policy ─────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.25)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.policy_rounded,
                          color: AppColors.warning, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cancellation within 24 hours of booking time is non-refundable.',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                              color: AppColors.darkTextSecondary, height: 1.4),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),

            // ── CTA ───────────────────────────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: const BoxDecoration(
                color: AppColors.darkNavBar,
                border: Border(
                    top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
              ),
              child: AppButton(
                label: 'Proceed to Payment',
                onTap: ctrl.proceedToPayment,
                icon: Icons.payment_rounded,
              ),
            ),
          ],
        );
      }),
    );
  }

  String _formatSlots(List<TimeOfDay> slots) {
    if (slots.isEmpty) return '—';
    final sorted = List<TimeOfDay>.from(slots)
      ..sort((a, b) => a.hour.compareTo(b.hour));
    return sorted.map((s) {
      final h   = s.hour > 12 ? s.hour - 12 : (s.hour == 0 ? 12 : s.hour);
      final suf = s.hour >= 12 ? 'PM' : 'AM';
      return '$h:00 $suf';
    }).join(', ');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Column(children: children),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Text(title,
    style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
        fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary));
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value,
      {this.valueColor = AppColors.darkTextSecondary, this.bold = false});
  final String label;
  final String value;
  final Color valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(label,
      style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 13, color: AppColors.darkTextHint)),
    const Spacer(),
    Flexible(
      child: Text(value,
        textAlign: TextAlign.right,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor)),
    ),
  ]);
}
