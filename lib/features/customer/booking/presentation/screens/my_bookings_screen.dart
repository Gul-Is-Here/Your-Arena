import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/models/booking_model.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<BookingController>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(children: const [
                  Text('My Bookings',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary)),
                ]),
              ),
              const SizedBox(height: 14),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const TabBar(
                  labelStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                  unselectedLabelStyle:
                      TextStyle(fontFamily: 'Poppins', fontSize: 12),
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.darkTextHint,
                  indicator: BoxDecoration(
                    color: AppColors.darkCardAlt,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerHeight: 0,
                  tabs: [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Past'),
                    Tab(text: 'Cancelled'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Obx(() {
                  if (ctrl.isLoading.value) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary));
                  }
                  return TabBarView(
                    children: [
                      _BookingList(
                          bookings: ctrl.upcomingBookings,
                          emptyMsg: 'No upcoming bookings'),
                      _BookingList(
                          bookings: ctrl.pastBookings,
                          emptyMsg: 'No past bookings'),
                      _BookingList(
                          bookings: ctrl.cancelledBookings,
                          emptyMsg: 'No cancelled bookings'),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.bookings, required this.emptyMsg});
  final List<BookingModel> bookings;
  final String emptyMsg;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.event_busy_rounded,
            color: AppColors.darkTextHint, size: 52),
        const SizedBox(height: 12),
        Text(emptyMsg,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                color: AppColors.darkTextSecondary)),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: bookings.length,
      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final BookingModel booking;

  Color get _statusColor {
    switch (booking.status) {
      case 'confirmed':         return AppColors.primary;
      case 'payment_submitted': return AppColors.warning;
      case 'completed':         return AppColors.info;
      case 'rejected':
      case 'cancelled':         return AppColors.error;
      default:                  return AppColors.darkTextHint;
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () =>
            Get.toNamed(AppRoutes.bookingDetail, arguments: booking),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.darkBorder, width: 0.5),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(booking.arenaName,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkTextPrimary))),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(booking.statusLabel,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _statusColor)),
              ),
            ]),
            const SizedBox(height: 6),
            if (booking.arenaArea.isNotEmpty || booking.arenaCity.isNotEmpty)
              Row(children: [
                const Icon(Icons.location_on_rounded,
                    color: AppColors.darkTextHint, size: 12),
                const SizedBox(width: 4),
                Text(
                    '${booking.arenaArea}${booking.arenaArea.isNotEmpty && booking.arenaCity.isNotEmpty ? ", " : ""}${booking.arenaCity}',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.darkTextHint)),
              ]),
            const SizedBox(height: 10),
            const Divider(color: AppColors.darkBorder, height: 1),
            const SizedBox(height: 10),
            Row(children: [
              _InfoChip(
                  icon: Icons.calendar_today_rounded,
                  label:
                      '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
              const SizedBox(width: 8),
              _InfoChip(
                  icon: Icons.access_time_rounded,
                  label:
                      '${booking.startTimeOfDay.hour}:00–${booking.endTimeOfDay.hour}:00'),
              const Spacer(),
              Text(CurrencyFormatter.format(booking.totalPrice),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ]),
          ]),
        ),
      );
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppColors.darkTextHint, size: 12),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.darkTextHint)),
      ]);
}
