import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/booking_model.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class OwnerBookingDetailScreen extends StatefulWidget {
  const OwnerBookingDetailScreen({super.key});

  @override
  State<OwnerBookingDetailScreen> createState() =>
      _OwnerBookingDetailScreenState();
}

class _OwnerBookingDetailScreenState extends State<OwnerBookingDetailScreen> {
  late final BookingModel _booking;
  late final OwnerController _ctrl;
  final _reasonCtrl = TextEditingController();
  bool _showRejectForm = false;
  bool _screenshotExpanded = false;

  @override
  void initState() {
    super.initState();
    _booking = Get.arguments as BookingModel;
    _ctrl = Get.find<OwnerController>();
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  // ── helpers ───────────────────────────────────────────────────────────────

  String _fmtTime(TimeOfDay t) {
    final h      = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$h:${t.minute.toString().padLeft(2, '0')} $suffix';
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'C';
  }

  // ── build ─────────────────────────────────────────────────────────────────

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
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Status banner ────────────────────────────────────────────────
            _StatusBanner(status: _booking.status),

            const SizedBox(height: 20),

            // ── Customer ─────────────────────────────────────────────────────
            _Section(
              title: 'Customer',
              child: Row(children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _initials(_booking.customerName),
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(_booking.customerName,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary)),
                    if (_booking.customerPhone.isNotEmpty)
                      Text(_booking.customerPhone,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.darkTextHint)),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // ── Booking details ───────────────────────────────────────────────
            _Section(
              title: 'Booking Details',
              child: Column(children: [
                _Row('Arena', _booking.arenaName),
                const SizedBox(height: 10),
                if (_booking.arenaArea.isNotEmpty ||
                    _booking.arenaCity.isNotEmpty) ...[
                  _Row(
                    'Location',
                    '${_booking.arenaArea}${_booking.arenaArea.isNotEmpty && _booking.arenaCity.isNotEmpty ? ", " : ""}${_booking.arenaCity}',
                  ),
                  const SizedBox(height: 10),
                ],
                _Row('Courts', _booking.courtNames),
                const SizedBox(height: 10),
                _Row('Date',
                    '${_booking.date.day}/${_booking.date.month}/${_booking.date.year}'),
                const SizedBox(height: 10),
                _Row(
                  'Time',
                  '${_fmtTime(_booking.startTimeOfDay)} – ${_fmtTime(_booking.endTimeOfDay)}',
                ),
                const SizedBox(height: 10),
                _Row('Total', CurrencyFormatter.format(_booking.totalPrice),
                    bold: true, valueColor: AppColors.primary),
                const SizedBox(height: 10),
                _Row('Advance (40%)',
                    CurrencyFormatter.format(_booking.advanceAmount),
                    valueColor: AppColors.warning),
                if (_booking.transactionId != null) ...[
                  const SizedBox(height: 10),
                  _Row('Transaction ID', _booking.transactionId!),
                ],
              ]),
            ),

            const SizedBox(height: 16),

            // ── Payment screenshot ────────────────────────────────────────────
            _Section(
              title: 'Payment Proof',
              child: _booking.paymentScreenshotUrl != null &&
                      _booking.paymentScreenshotUrl!.isNotEmpty
                  ? Column(children: [
                      GestureDetector(
                        onTap: () => setState(
                            () => _screenshotExpanded = !_screenshotExpanded),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedCrossFade(
                            duration: const Duration(milliseconds: 300),
                            crossFadeState: _screenshotExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: SizedBox(
                              height: 180,
                              width: double.infinity,
                              child: Image.network(
                                _booking.paymentScreenshotUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _screenshotError(),
                              ),
                            ),
                            secondChild: Image.network(
                              _booking.paymentScreenshotUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  _screenshotError(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _screenshotExpanded
                            ? 'Tap to collapse'
                            : 'Tap to expand',
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.darkTextHint),
                        textAlign: TextAlign.center,
                      ),
                    ])
                  : Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.darkCardAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        Icon(Icons.receipt_long_rounded,
                            size: 36,
                            color: AppColors.darkTextHint
                                .withValues(alpha: 0.3)),
                        const SizedBox(height: 6),
                        const Text('No screenshot uploaded',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppColors.darkTextHint)),
                      ]),
                    ),
            ),

            // ── Owner note ────────────────────────────────────────────────────
            if (_booking.ownerNote != null &&
                _booking.ownerNote!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(
                title: 'Owner Note',
                child: Text(_booking.ownerNote!,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.darkTextSecondary)),
              ),
            ],

            const SizedBox(height: 24),

            // ── Actions (payment_submitted) ───────────────────────────────────
            if (_booking.status == 'payment_submitted') ...[
              if (_showRejectForm) ...[
                const Text('Rejection Reason',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary)),
                const SizedBox(height: 8),
                TextField(
                  controller: _reasonCtrl,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.darkTextPrimary),
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        'e.g. Payment amount mismatch, wrong account number...',
                    hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.darkTextHint),
                    filled: true,
                    fillColor: AppColors.darkCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.darkBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.error, width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.darkBorder),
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
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontFamily: 'Poppins', fontSize: 13)),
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
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Confirm Reject',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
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
                  onPressed: () =>
                      setState(() => _showRejectForm = true),
                  icon: const Icon(Icons.cancel_rounded, size: 16),
                  label: const Text('Reject Booking',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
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

            // ── Check-in action (confirmed) ───────────────────────────────────
            if (_booking.status == 'confirmed' && !_booking.isCheckedIn) ...[
              AppButton(
                label: 'Mark as Checked In',
                onTap: () => _ctrl.checkInBooking(_booking.id),
                icon: Icons.qr_code_scanner_rounded,
              ),
            ],

            if (_booking.isCheckedIn) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                ),
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Icon(Icons.check_circle_rounded,
                      color: Color(0xFF10B981), size: 18),
                  SizedBox(width: 8),
                  Text('Customer Checked In ✓',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981))),
                ]),
              ),
            ],

            const SizedBox(height: 32),
          ]),
        ),
      );

  Widget _screenshotError() => Container(
        height: 120,
        color: AppColors.darkCardAlt,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.broken_image_rounded,
              size: 36, color: AppColors.darkTextHint),
          const SizedBox(height: 6),
          const Text('Failed to load image',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint)),
        ]),
      );
}

// ── Shared widgets ────────────────────────────────────────────────────────────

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
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTextHint,
                  letterSpacing: 0.5)),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value,
      {this.bold = false,
      this.valueColor = AppColors.darkTextSecondary});
  final String label;
  final String value;
  final bool bold;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Row(children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.darkTextHint)),
        const Spacer(),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  color: valueColor)),
        ),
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
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Text(desc,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint)),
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
        return ('Booking Rejected', AppColors.error, Icons.cancel_rounded,
            'You rejected this booking');
      case 'cancelled':
        return ('Cancelled by Customer', AppColors.darkTextHint,
            Icons.do_not_disturb_rounded, 'Customer cancelled');
      default:
        return ('Pending Payment', AppColors.darkTextHint,
            Icons.hourglass_top_rounded, 'Awaiting customer payment');
    }
  }
}
