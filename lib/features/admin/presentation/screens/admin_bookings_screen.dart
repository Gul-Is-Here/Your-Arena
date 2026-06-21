import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class AdminBookingsScreen extends StatelessWidget {
  const AdminBookingsScreen({super.key});

  static const _filters = [
    ('all',       'All'),
    ('confirmed', 'Confirmed'),
    ('pending',   'Pending'),
    ('cancelled', 'Cancelled'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Bookings',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Obx(() {
            final current = ctrl.bookingStatusFilter.value;
            return SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _filters.map((f) {
                  final (value, label) = f;
                  final sel = current == value;
                  return GestureDetector(
                    onTap: () => ctrl.bookingStatusFilter.value = value,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? kAdminAccent.withValues(alpha: 0.15)
                            : AppColors.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: sel
                                ? kAdminAccentLight
                                : AppColors.darkBorder),
                      ),
                      child: Text(label,
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: sel
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: sel
                                  ? kAdminAccentLight
                                  : AppColors.darkTextSecondary)),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ),
      ),
      body: Obx(() {
        final list = ctrl.filteredBookings;
        if (list.isEmpty) {
          return const Center(
              child: Text('No bookings found',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 14, color: AppColors.darkTextHint)));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: list.length,
          itemBuilder: (_, i) => _BookingTile(booking: list[i]),
        );
      }),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});
  final MockBooking booking;

  @override
  Widget build(BuildContext context) {
    final arena = booking.arena;
    final (statusLabel, statusColor) = switch (booking.status) {
      'confirmed' => ('Confirmed', AppColors.primary),
      'pending'   => ('Pending',   AppColors.warning),
      'cancelled' => ('Cancelled', AppColors.error),
      _           => ('Unknown',   AppColors.darkTextHint),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(arena.name,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(statusLabel,
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: statusColor)),
          ),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.calendar_today_rounded,
              size: 12, color: AppColors.darkTextHint),
          const SizedBox(width: 4),
          Text(_fmt(booking.date),
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
          const SizedBox(width: 12),
          const Icon(Icons.access_time_rounded,
              size: 12, color: AppColors.darkTextHint),
          const SizedBox(width: 4),
          Text('${booking.startTime.hour}:00 – ${booking.endTime.hour}:00',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
          const Spacer(),
          Text('PKR ${booking.totalPrice.toStringAsFixed(0)}',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary)),
        ]),
        if (booking.courts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(booking.courts.map((c) => c.name).join(', '),
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 10, color: AppColors.darkTextSecondary)),
        ],
        if (booking.isCheckedIn) ...[
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.qr_code_scanner_rounded,
                size: 11, color: AppColors.primary),
            const SizedBox(width: 4),
            const Text('Checked In',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, color: AppColors.primary)),
          ]),
        ],
      ]),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year.toString().substring(2)}';
}
