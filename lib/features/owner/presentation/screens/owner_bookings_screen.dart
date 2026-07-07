import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/booking_model.dart';

class OwnerBookingsScreen extends StatelessWidget {
  const OwnerBookingsScreen({super.key});

  static const _tabs = [
    ('all',               'All'),
    ('payment_submitted', 'Needs Approval'),
    ('confirmed',         'Confirmed'),
    ('completed',         'Completed'),
    ('cancelled',         'Cancelled'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        title: const Text('Bookings'),
        automaticallyImplyLeading: false,
        actions: [
          // QR scanner shortcut
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded,
                color: AppColors.darkTextSecondary),
            tooltip: 'Scan customer QR',
            onPressed: () => Get.toNamed(AppRoutes.ownerQrScanner),
          ),
          // Arena filter dropdown
          Obx(() {
            final arenas = ctrl.myArenas;
            return PopupMenuButton<String>(
              color: AppColors.darkCard,
              icon: const Icon(Icons.filter_list_rounded,
                  color: AppColors.darkTextSecondary),
              onSelected: (v) => ctrl.selectedArenaFilter.value = v,
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'all',
                  child: Text('All Arenas',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.darkTextPrimary)),
                ),
                ...arenas.map((a) => PopupMenuItem(
                      value: a.id,
                      child: Text(a.name,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextPrimary)),
                    )),
              ],
            );
          }),
        ],
      ),
      body: Column(
        children: [
          // ── Tab strip ─────────────────────────────────────────────────────
          Obx(() {
            final filterStatus = ctrl.bookingFilterStatus.value;
            final pendingCt = ctrl.allOwnerBookings
                .where((b) => b.status == 'payment_submitted')
                .length;
            return SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _tabs.length,
                itemBuilder: (_, i) {
                  final (value, label) = _tabs[i];
                  final selected  = filterStatus == value;
                  final isPending = value == 'payment_submitted';
                  return GestureDetector(
                    onTap: () => ctrl.bookingFilterStatus.value = value,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accent.withValues(alpha: 0.15)
                            : AppColors.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : AppColors.darkBorder,
                        ),
                      ),
                      child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        if (isPending && pendingCt > 0) ...[
                          Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: AppColors.warning,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                                child: Text('$pendingCt',
                                    style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white))),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(label,
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.darkTextHint)),
                      ]),
                    ),
                  );
                },
              ),
            );
          }),

          const SizedBox(height: 12),

          // ── Booking list ──────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary));
              }
              final list = ctrl.filteredBookings;
              if (list.isEmpty) {
                return Center(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 56,
                        color:
                            AppColors.darkTextHint.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    const Text('No bookings found',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: AppColors.darkTextHint)),
                  ]),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: list.length,
                itemBuilder: (_, i) => _BookingCard(booking: list[i]),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final BookingModel booking;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () =>
            Get.toNamed(AppRoutes.ownerBookingDetail, arguments: booking),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: booking.status == 'payment_submitted'
                ? AppColors.warning.withValues(alpha: 0.05)
                : AppColors.darkCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: booking.status == 'payment_submitted'
                  ? AppColors.warning.withValues(alpha: 0.4)
                  : AppColors.darkBorder,
              width: booking.status == 'payment_submitted' ? 1 : 0.5,
            ),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(children: [
              Expanded(
                  child: Text(booking.arenaName,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkTextPrimary))),
              _StatusBadge(status: booking.status),
            ]),
            const SizedBox(height: 4),
            Text(booking.courtNames,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.darkTextSecondary)),
            // Customer name
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.person_rounded,
                  size: 12, color: AppColors.darkTextHint),
              const SizedBox(width: 4),
              Text(booking.customerName,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.darkTextHint)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 13, color: AppColors.darkTextHint),
              const SizedBox(width: 5),
              Text(
                '${booking.date.day}/${booking.date.month}/${booking.date.year}  '
                '${booking.startTimeOfDay.hour}:00 – ${booking.endTimeOfDay.hour}:00',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.darkTextHint),
              ),
              const Spacer(),
              Text(CurrencyFormatter.format(booking.totalPrice),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ]),
            if (booking.status == 'payment_submitted') ...[
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.receipt_long_rounded,
                    size: 13, color: AppColors.warning),
                const SizedBox(width: 5),
                Text(
                  booking.transactionId != null
                      ? 'Txn: ${booking.transactionId}'
                      : 'Payment screenshot uploaded',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.warning,
                      fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                const Text('Tap to review →',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.warning)),
              ]),
            ],
          ]),
        ),
      );
}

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
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color)),
    );
  }

  (String, Color) _resolve(String s) => switch (s) {
        'confirmed'         => ('Confirmed',      AppColors.primary),
        'payment_submitted' => ('Needs Approval', AppColors.warning),
        'completed'         => ('Completed',      const Color(0xFF10B981)),
        'cancelled'         => ('Cancelled',      AppColors.darkTextHint),
        'rejected'          => ('Rejected',       AppColors.error),
        _                   => ('Pending',        AppColors.darkTextHint),
      };
}
