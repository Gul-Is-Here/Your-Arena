import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class SlotSelectionScreen extends StatelessWidget {
  const SlotSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<BookingController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        title: const Text('Select Date & Time'),
        leading: GestureDetector(
            onTap: Get.back,
            child: const Icon(Icons.arrow_back_rounded)),
      ),
      body: Obx(() {
        final arena = ctrl.selectedArena.value;
        if (arena == null) {
          Get.back();
          return const SizedBox.shrink();
        }
        final slots = ctrl.generateSlots();

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Arena + courts summary ─────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.darkBorder, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.stadium_rounded,
                                color: AppColors.primary, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(arena.name,
                                      style: const TextStyle(
                                          fontFamily: 'Poppins', fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkTextPrimary)),
                                    Text('${arena.area}, ${arena.city}',
                                      style: const TextStyle(
                                          fontFamily: 'Poppins', fontSize: 12,
                                          color: AppColors.darkTextHint)),
                                  ]),
                            ),
                          ]),
                          // Selected courts chips
                          if (ctrl.selectedCourts.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Divider(
                                height: 1,
                                color: AppColors.darkBorder,
                                thickness: 0.5),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: ctrl.selectedCourts
                                  .map((c) => _CourtChip(court: c))
                                  .toList(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${CurrencyFormatter.format(ctrl.totalHourlyRate)}/hr combined',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: AppColors.primary),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Date picker ─────────────────────────────────────────
                    const Text('Select Date',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 16, fontWeight: FontWeight.w600,
                          color: AppColors.darkTextPrimary)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 76,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 14,
                        itemBuilder: (_, i) {
                          final d =
                              DateTime.now().add(Duration(days: i + 1));
                          return Obx(() {
                            final selected =
                                ctrl.selectedDate.value != null &&
                                    _sameDay(ctrl.selectedDate.value!, d);
                            return GestureDetector(
                              onTap: () => ctrl.selectDate(d),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(right: 8),
                                width: 56,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.darkCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.darkBorder),
                                ),
                                child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(_weekday(d.weekday),
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 10,
                                            color: selected
                                                ? AppColors.darkBg
                                                : AppColors.darkTextHint)),
                                      Text('${d.day}',
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? AppColors.darkBg
                                                : AppColors.darkTextPrimary)),
                                      Text(_monthShort(d.month),
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 10,
                                            color: selected
                                                ? AppColors.darkBg
                                                : AppColors.darkTextHint)),
                                    ]),
                              ),
                            );
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 20),
                    Row(children: [
                      const Expanded(
                        child: Text('Available Time Slots',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 16, fontWeight: FontWeight.w600,
                              color: AppColors.darkTextPrimary)),
                      ),
                      _LegendDot(
                          color: AppColors.primary, label: 'Available'),
                      const SizedBox(width: 10),
                      _LegendDot(
                          color: AppColors.darkBorder.withValues(alpha: 0.35),
                          label: 'Booked'),
                    ]),

                    // Multi-court availability note
                    if (ctrl.selectedCourts.length > 1) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 13, color: AppColors.darkTextHint),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'A slot is shown as booked if unavailable on ANY selected court.',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 11, color: AppColors.darkTextHint),
                          ),
                        ),
                      ]),
                    ],

                    const SizedBox(height: 10),

                    // ── Slot grid ───────────────────────────────────────────
                    Obx(() {
                      if (ctrl.isLoadingSlots.value) {
                        return Container(
                          height: 120,
                          alignment: Alignment.center,
                          child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary),
                            ),
                            const SizedBox(height: 10),
                            const Text('Checking availability…',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    color: AppColors.darkTextHint)),
                          ]),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.8,
                        ),
                        itemCount: slots.length,
                        itemBuilder: (_, i) {
                          final slot = slots[i];
                          final unavailable = ctrl.isSlotUnavailable(slot);
                          final selected   = ctrl.isSlotSelected(slot);
                          return GestureDetector(
                            onTap: unavailable
                                ? null
                                : () => ctrl.toggleSlot(slot),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: unavailable
                                    ? AppColors.darkBorder
                                        .withValues(alpha: 0.35)
                                    : selected
                                        ? AppColors.primary
                                        : AppColors.darkCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: unavailable
                                      ? AppColors.darkBorder
                                      : selected
                                          ? AppColors.primary
                                          : AppColors.darkBorder,
                                  width: selected ? 1.5 : 0.5,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    _formatSlot(slot),
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: unavailable
                                          ? AppColors.darkTextHint
                                              .withValues(alpha: 0.5)
                                          : selected
                                              ? AppColors.darkBg
                                              : AppColors.darkTextSecondary,
                                      decoration: unavailable
                                          ? TextDecoration.lineThrough
                                          : null,
                                      decorationColor: AppColors.darkTextHint,
                                    ),
                                  ),
                                  // Diagonal cross for booked slots
                                  if (unavailable)
                                    Positioned.fill(
                                      child: CustomPaint(
                                          painter: _CrossPainter()),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ── Bottom bar ────────────────────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: const BoxDecoration(
                color: AppColors.darkNavBar,
                border: Border(
                    top: BorderSide(
                        color: AppColors.darkBorder, width: 0.5)),
              ),
              child: Obx(() => Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${ctrl.selectedSlots.length} slot(s) selected',
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, color: AppColors.darkTextHint),
                  ),
                  Text(
                    CurrencyFormatter.format(ctrl.totalAmount),
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: AppColors.primary),
                  ),
                ]),
                const SizedBox(width: 16),
                Expanded(
                  child: AppButton(
                    label: 'Confirm Slots',
                    onTap: ctrl.proceedFromSlotSelection,
                    enabled: ctrl.selectedSlots.isNotEmpty,
                  ),
                ),
              ])),
            ),
          ],
        );
      }),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _weekday(int d) =>
      ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d];

  String _monthShort(int m) =>
      ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];

  String _formatSlot(TimeOfDay t) {
    final h      = t.hour;
    final suffix = h >= 12 ? 'PM' : 'AM';
    final disp   = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$disp:00 $suffix';
  }
}

class _CourtChip extends StatelessWidget {
  const _CourtChip({required this.court});
  final CourtModel court;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(sportIcon(court.sport), size: 12, color: AppColors.primary),
      const SizedBox(width: 4),
      Text(court.name,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
            fontWeight: FontWeight.w600, color: AppColors.primary)),
    ]),
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(children: [
    Container(
        width: 8, height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 4),
    Text(label,
      style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 10, color: AppColors.darkTextHint)),
  ]);
}

/// Draws a subtle diagonal line across a slot to mark it as booked.
class _CrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.darkTextHint.withValues(alpha: 0.2)
      ..strokeWidth = 1.0;
    canvas.drawLine(
        Offset(0, size.height), Offset(size.width, 0), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => false;
}
