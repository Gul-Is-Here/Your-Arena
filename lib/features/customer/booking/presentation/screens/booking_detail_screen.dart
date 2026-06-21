import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = Get.arguments as MockBooking;
    final ctrl    = Get.find<BookingController>();

    Color statusColor() {
      switch (booking.status) {
        case 'confirmed':         return AppColors.primary;
        case 'payment_submitted': return AppColors.warning;
        case 'completed':         return AppColors.info;
        case 'rejected':
        case 'cancelled':         return AppColors.error;
        default:                  return AppColors.darkTextHint;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(title: const Text('Booking Detail'),
          leading: GestureDetector(onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded))),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Status banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: statusColor().withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: statusColor().withValues(alpha: 0.3)),
                  ),
                  child: Row(children: [
                    Icon(_statusIcon(booking.status), color: statusColor(), size: 24),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(booking.statusLabel, style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 16,
                        fontWeight: FontWeight.w700, color: statusColor())),
                      const Text('Booking Status', style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 11, color: AppColors.darkTextHint)),
                    ]),
                    const Spacer(),
                    Text('#${booking.id.toUpperCase()}', style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 11, color: AppColors.darkTextHint)),
                  ]),
                ),

                const SizedBox(height: 20),

                // Arena info
                _Section('Arena', children: [
                  _Row('Name', booking.arena.name),
                  _Row('Location', '${booking.arena.area}, ${booking.arena.city}'),
                  _Row('Sport', booking.arena.sport),
                  _Row('Type', booking.arena.isIndoor ? 'Indoor' : 'Outdoor'),
                ]),

                const SizedBox(height: 16),

                // Booking info
                _Section('Booking Details', children: [
                  _Row('Date', '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
                  _Row('Time', '${booking.startTime.hour}:00 – ${booking.endTime.hour}:00'),
                  _Row('Duration', '${booking.endTime.hour - booking.startTime.hour} hour(s)'),
                  if (booking.transactionId != null)
                    _Row('Transaction ID', booking.transactionId!),
                ]),

                const SizedBox(height: 16),

                // Payment
                _Section('Payment', children: [
                  if (booking.discountPercent > 0) ...[
                    _Row('Original Price',
                        CurrencyFormatter.format(booking.originalPrice),
                        strikethrough: true,
                        color: AppColors.darkTextHint),
                    _Row('Discount (${booking.discountPercent}% off)',
                        '– ${CurrencyFormatter.format(booking.discountSaving)}',
                        color: const Color(0xFF10B981)),
                  ],
                  _Row('Total Amount', CurrencyFormatter.format(booking.totalPrice),
                      bold: true),
                  _Row('Advance Paid (40%)', CurrencyFormatter.format(booking.advanceAmount)),
                  if (booking.status == 'confirmed')
                    _Row('Remaining (at venue)', CurrencyFormatter.format(
                        booking.totalPrice - booking.advanceAmount)),
                ]),

                const SizedBox(height: 16),

                // Owner contact
                _Section('Owner Contact', children: [
                  _Row('Name', booking.arena.ownerName),
                  _Row('Phone', booking.arena.ownerPhone),
                  _Row('JazzCash', booking.arena.jazzcashNumber),
                ]),

                const SizedBox(height: 24),
              ]),
            ),
          ),

          // Actions
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16,
                MediaQuery.of(context).padding.bottom + 12),
            decoration: const BoxDecoration(
              color: AppColors.darkNavBar,
              border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (booking.status == 'confirmed') ...[
                AppButton(
                  label: 'Show QR Code',
                  onTap: () => Get.toNamed(AppRoutes.bookingQr, arguments: booking),
                  icon: Icons.qr_code_rounded,
                ),
                const SizedBox(height: 10),
              ],
              if (booking.status == 'completed')
                AppButton(
                  label: 'Write a Review',
                  onTap: () => Get.toNamed(AppRoutes.reviewArena, arguments: booking),
                  icon: Icons.rate_review_rounded,
                ),
              if (booking.status == 'confirmed' || booking.status == 'payment_submitted') ...[
                AppButton.outline(
                  label: 'Cancel Booking',
                  onTap: () => _confirmCancel(context, ctrl, booking.id),
                  color: AppColors.error,
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'confirmed':         return Icons.check_circle_rounded;
      case 'payment_submitted': return Icons.pending_rounded;
      case 'completed':         return Icons.done_all_rounded;
      case 'rejected':          return Icons.cancel_rounded;
      case 'cancelled':         return Icons.cancel_outlined;
      default:                  return Icons.info_rounded;
    }
  }

  void _confirmCancel(BuildContext context, BookingController ctrl, String id) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Cancel Booking?', style: TextStyle(fontFamily: 'Poppins',
          fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
      content: const Text('This may result in loss of advance payment per cancellation policy.',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
          child: const Text('Keep', style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () { Get.back(); ctrl.cancelBooking(id); },
          child: const Text('Cancel Booking', style: TextStyle(color: AppColors.error))),
      ],
    ));
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, {required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
          fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.darkBorder, width: 0.5)),
        child: Column(children: List.generate(children.length, (i) => Column(children: [
          children[i],
          if (i < children.length - 1) const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: AppColors.darkBorder, height: 1)),
        ]))),
      ),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value,
      {this.bold = false,
      this.strikethrough = false,
      this.color});
  final String label, value;
  final bool bold;
  final bool strikethrough;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(label, style: const TextStyle(fontFamily: 'Poppins',
        fontSize: 12, color: AppColors.darkTextHint)),
    const Spacer(),
    Flexible(
      child: Text(value,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: color ?? AppColors.darkTextPrimary,
          decoration: strikethrough ? TextDecoration.lineThrough : null,
        ),
      ),
    ),
  ]);
}
