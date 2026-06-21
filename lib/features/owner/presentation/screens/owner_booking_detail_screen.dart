import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class OwnerBookingDetailScreen extends StatefulWidget {
  const OwnerBookingDetailScreen({super.key});

  @override
  State<OwnerBookingDetailScreen> createState() =>
      _OwnerBookingDetailScreenState();
}

class _OwnerBookingDetailScreenState extends State<OwnerBookingDetailScreen> {
  late final MockBooking _booking;
  late final OwnerController _ctrl;
  final _reasonCtrl = TextEditingController();
  bool _showRejectForm = false;

  @override
  void initState() {
    super.initState();
    _booking = Get.arguments as MockBooking;
    _ctrl = Get.find<OwnerController>();
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.darkBg,
    appBar: AppBar(
      backgroundColor: AppColors.darkBg,
      title: const Text('Booking Detail'),
      leading: GestureDetector(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_rounded)),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Status banner ──────────────────────────────────────────────────
        _StatusBanner(status: _booking.status),

        const SizedBox(height: 20),

        // ── Customer section (mock) ────────────────────────────────────────
        _Section(
          title: 'Customer',
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient, shape: BoxShape.circle),
              child: const Center(child: Text('CU',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                    fontWeight: FontWeight.w700, color: Colors.white))),
            ),
            const SizedBox(width: 12),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Customer User', style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
              Text('+92 300 0000000', style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextHint)),
            ]),
          ]),
        ),

        const SizedBox(height: 16),

        // ── Booking details ────────────────────────────────────────────────
        _Section(
          title: 'Booking Details',
          child: Column(children: [
            _Row('Arena',    _booking.arena.name),
            const SizedBox(height: 10),
            _Row('Courts',   _booking.courtNames),
            const SizedBox(height: 10),
            _Row('Date',
              '${_booking.date.day}/${_booking.date.month}/${_booking.date.year}'),
            const SizedBox(height: 10),
            _Row('Time',
              '${_booking.startTime.format(context)} – ${_booking.endTime.format(context)}'),
            const SizedBox(height: 10),
            _Row('Total',    CurrencyFormatter.format(_booking.totalPrice),
                bold: true, valueColor: AppColors.primary),
            const SizedBox(height: 10),
            _Row('Advance (40%)',
              CurrencyFormatter.format(_booking.totalPrice * 0.4),
              valueColor: AppColors.warning),
          ]),
        ),

        const SizedBox(height: 16),

        // ── Payment info ───────────────────────────────────────────────────
        _Section(
          title: 'Payment',
          child: Column(children: [
            if (_booking.transactionId != null) ...[
              _Row('Transaction ID', _booking.transactionId!),
              const SizedBox(height: 10),
            ],
            // Mock screenshot preview
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.darkCardAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Center(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_rounded,
                      size: 48, color: AppColors.primary.withValues(alpha: 0.4)),
                  const SizedBox(height: 8),
                  const Text('Payment Screenshot',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, color: AppColors.darkTextHint)),
                  const Text('(Mock – Phase 5: Firebase Storage)',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 10, color: AppColors.darkTextHint)),
                ],
              )),
            ),
          ]),
        ),

        if (_booking.ownerNote != null) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Owner Note',
            child: Text(_booking.ownerNote!,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, color: AppColors.darkTextSecondary)),
          ),
        ],

        const SizedBox(height: 24),

        // ── Actions (only show for pending approval) ───────────────────────
        if (_booking.status == 'payment_submitted') ...[
          if (_showRejectForm) ...[
            const Text('Rejection Reason',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonCtrl,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, color: AppColors.darkTextPrimary),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g. Payment amount mismatch, wrong account number...',
                hintStyle: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.darkTextHint),
                filled: true,
                fillColor: AppColors.darkCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.darkBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.error, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.darkBorder),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      setState(() => _showRejectForm = false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.darkTextSecondary,
                    side: const BorderSide(color: AppColors.darkBorder),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Cancel',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      _ctrl.rejectBooking(_booking.id, _reasonCtrl.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Confirm Reject',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ] else ...[
            AppButton(
              label: 'Approve Payment',
              onTap: () => _ctrl.approveBooking(_booking.id),
              icon: Icons.check_circle_rounded,
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() => _showRejectForm = true),
              icon: const Icon(Icons.cancel_rounded, size: 16),
              label: const Text('Reject Booking',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ],

        const SizedBox(height: 32),
      ]),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.darkCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 12, fontWeight: FontWeight.w700,
            color: AppColors.darkTextHint,
            letterSpacing: 0.5)),
      const SizedBox(height: 12),
      child,
    ]),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value,
      {this.bold = false, this.valueColor = AppColors.darkTextSecondary});
  final String label;
  final String value;
  final bool bold;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(label,
      style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 13, color: AppColors.darkTextHint)),
    const Spacer(),
    Flexible(child: Text(value,
      textAlign: TextAlign.right,
      style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: valueColor))),
  ]);
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon, desc) = _resolve(status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
          Text(desc,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.darkTextHint)),
        ]),
      ]),
    );
  }

  (String, Color, IconData, String) _resolve(String s) {
    switch (s) {
      case 'payment_submitted':
        return ('Awaiting Your Approval', AppColors.warning,
            Icons.pending_actions_rounded,
            'Customer has submitted payment proof');
      case 'confirmed':
        return ('Booking Confirmed', AppColors.primary,
            Icons.check_circle_rounded, 'Payment approved');
      case 'completed':
        return ('Completed', const Color(0xFF10B981),
            Icons.done_all_rounded, 'Session completed');
      case 'rejected':
        return ('Booking Rejected', AppColors.error,
            Icons.cancel_rounded, 'You rejected this booking');
      case 'cancelled':
        return ('Cancelled by Customer', AppColors.darkTextHint,
            Icons.do_not_disturb_rounded, 'Customer cancelled');
      default:
        return ('Pending Payment', AppColors.darkTextHint,
            Icons.hourglass_top_rounded, 'Awaiting customer payment');
    }
  }
}
