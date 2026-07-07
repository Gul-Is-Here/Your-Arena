import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/shared/models/booking_model.dart';

/// QR data format: "YA:B:{bookingId}"
/// The owner's scanner decodes this to look up the booking.
class BookingQrScreen extends StatelessWidget {
  const BookingQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = Get.arguments as BookingModel;
    final qrData  = 'YA:B:${booking.id}';

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        leading: GestureDetector(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_rounded,
              color: AppColors.darkTextPrimary),
        ),
        title: const Text('Booking QR Code',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded,
                color: AppColors.darkTextSecondary),
            tooltip: 'Copy booking ID',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: booking.id));
              Get.snackbar(
                'Copied',
                'Booking ID copied to clipboard',
                backgroundColor: AppColors.darkCard,
                colorText: AppColors.darkTextPrimary,
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
          // ── Header instruction ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.info_outline_rounded,
                  color: AppColors.primary, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Show this QR code to the arena staff at the entrance to check in.',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.primary,
                      height: 1.4),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 28),

          // ── QR code card ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(children: [
              QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF0A0F1E),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF0A0F1E),
                ),
              ),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Center(
                    child: Text('Y',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 6),
                const Text('YourArena',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A0F1E))),
              ]),
            ]),
          ),

          const SizedBox(height: 20),

          // ── Booking ID chip ──────────────────────────────────────────
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.confirmation_number_rounded,
                  size: 14, color: AppColors.darkTextHint),
              const SizedBox(width: 6),
              Text(
                'Booking ID: ${booking.id.toUpperCase()}',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextSecondary,
                    letterSpacing: 0.5),
              ),
            ]),
          ),

          const SizedBox(height: 28),

          // ── Booking summary card ─────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.darkBorder, width: 0.5),
            ),
            child: Column(children: [
              _SummaryRow(
                icon: Icons.stadium_rounded,
                label: 'Arena',
                value: booking.arenaName,
                color: AppColors.accent,
              ),
              const _Divider(),
              _SummaryRow(
                icon: Icons.sports_rounded,
                label: 'Courts',
                value: booking.courtNames,
                color: AppColors.primary,
              ),
              const _Divider(),
              _SummaryRow(
                icon: Icons.calendar_today_rounded,
                label: 'Date',
                value: _formatDate(booking.date),
                color: AppColors.darkTextSecondary,
              ),
              const _Divider(),
              _SummaryRow(
                icon: Icons.schedule_rounded,
                label: 'Time',
                value: '${_fmtTime(booking.startTimeOfDay)} – ${_fmtTime(booking.endTimeOfDay)}',
                color: AppColors.darkTextSecondary,
              ),
              const _Divider(),
              _SummaryRow(
                icon: Icons.payments_rounded,
                label: 'Total',
                value: CurrencyFormatter.format(booking.totalPrice),
                color: AppColors.primary,
                bold: true,
              ),
              const _Divider(),
              _SummaryRow(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Remaining at venue',
                value: CurrencyFormatter.format(
                    booking.totalPrice - booking.advanceAmount),
                color: AppColors.warning,
                bold: true,
              ),
            ]),
          ),

          const SizedBox(height: 20),

          // ── Check-in status ──────────────────────────────────────────
          if (booking.isCheckedIn)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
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
                      color: Color(0xFF10B981), size: 20),
                  SizedBox(width: 8),
                  Text('Checked In ✓',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981))),
                ],
              ),
            ),

          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month]} ${d.year}';
  }

  String _fmtTime(TimeOfDay t) {
    final h      = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$h:${t.minute.toString().padLeft(2, '0')} $suffix';
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Icon(icon, size: 16, color: color.withValues(alpha: 0.8)),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.darkTextHint)),
          const Spacer(),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight:
                        bold ? FontWeight.w700 : FontWeight.w500,
                    color: bold ? color : AppColors.darkTextPrimary)),
          ),
        ]),
      );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: AppColors.darkBorder);
}
