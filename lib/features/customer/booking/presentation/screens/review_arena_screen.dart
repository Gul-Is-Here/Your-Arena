import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_rating_bar.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';

class ReviewArenaScreen extends StatelessWidget {
  const ReviewArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = Get.arguments as MockBooking;
    final ctrl    = Get.find<BookingController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(title: const Text('Write a Review'),
          leading: GestureDetector(onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded))),
      body: Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Arena card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.darkBorder, width: 0.5)),
                child: Row(children: [
                  const Icon(Icons.sports_cricket_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(booking.arena.name, style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                    Text('${booking.arena.area}, ${booking.arena.city}',
                      style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 12, color: AppColors.darkTextHint)),
                  ])),
                ]),
              ),

              const SizedBox(height: 28),

              const Center(child: Text('Rate your experience', style: TextStyle(
                fontFamily: 'Poppins', fontSize: 16,
                fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary))),
              const SizedBox(height: 16),

              // Star rating
              Center(child: Obx(() => AppRatingBar.interactive(
                rating: ctrl.reviewRating.value,
                size: 44,
                onRatingChanged: (r) => ctrl.reviewRating.value = r,
              ))),

              const SizedBox(height: 8),
              Obx(() => Center(child: Text(
                ctrl.reviewRating.value == 0 ? 'Tap to rate'
                    : ctrl.reviewRating.value <= 2 ? 'Poor'
                    : ctrl.reviewRating.value <= 3 ? 'Average'
                    : ctrl.reviewRating.value <= 4 ? 'Good'
                    : 'Excellent!',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: ctrl.reviewRating.value == 0
                        ? AppColors.darkTextHint : AppColors.primary,
                    fontWeight: FontWeight.w500),
              ))),

              const SizedBox(height: 24),

              AppTextField(
                controller: ctrl.reviewCtrl,
                label: 'Your Review (optional)',
                hint: 'Tell others about your experience...',
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
            ]),
          ),
        ),

        Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16,
              MediaQuery.of(context).padding.bottom + 12),
          decoration: const BoxDecoration(
            color: AppColors.darkNavBar,
            border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
          ),
          child: Obx(() => AppButton(
            label: 'Submit Review',
            onTap: () => ctrl.submitReview(booking.id),
            isLoading: ctrl.isSubmittingReview.value,
            icon: Icons.rate_review_rounded,
          )),
        ),
      ]),
    );
  }
}
