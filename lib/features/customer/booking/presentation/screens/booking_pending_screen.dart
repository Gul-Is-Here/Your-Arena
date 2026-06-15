import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class BookingPendingScreen extends StatelessWidget {
  const BookingPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated icon
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pending_rounded,
                      color: AppColors.warning, size: 52),
                ),
              ),
              const SizedBox(height: 28),
              const Text('Payment Submitted!', style: TextStyle(
                fontFamily: 'Poppins', fontSize: 24,
                fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
              const SizedBox(height: 12),
              const Text(
                "We've sent your payment proof to the arena owner.\nYou'll receive a confirmation within 2 hours.",
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkTextSecondary, height: 1.6),
              ),
              const SizedBox(height: 32),

              // Status steps
              _StatusStep(icon: Icons.upload,
                  label: 'Payment proof uploaded', done: true),
              _StatusStep(icon: Icons.pending_rounded,
                  label: 'Waiting for owner confirmation', done: false, active: true),
              _StatusStep(icon: Icons.check_circle_rounded,
                  label: 'Booking confirmed', done: false),

              const SizedBox(height: 40),

              AppButton(
                label: 'View My Bookings',
                onTap: () => Get.offAllNamed(AppRoutes.customerMain),
              ),
              const SizedBox(height: 12),
              AppButton.ghost(
                label: 'Go to Home',
                onTap: () => Get.offAllNamed(AppRoutes.customerMain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  const _StatusStep({required this.icon, required this.label,
      required this.done, this.active = false});
  final IconData icon;
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: done
              ? AppColors.primary.withValues(alpha: 0.12)
              : active
                  ? AppColors.warning.withValues(alpha: 0.12)
                  : AppColors.darkCard,
          shape: BoxShape.circle,
          border: Border.all(
            color: done ? AppColors.primary : active ? AppColors.warning : AppColors.darkBorder,
          ),
        ),
        child: Icon(icon,
            color: done ? AppColors.primary : active ? AppColors.warning : AppColors.darkTextHint,
            size: 18),
      ),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(
        fontFamily: 'Poppins', fontSize: 13,
        color: done || active ? AppColors.darkTextPrimary : AppColors.darkTextHint,
        fontWeight: done || active ? FontWeight.w500 : FontWeight.w400,
      )),
      if (active) ...[
        const Spacer(),
        const SizedBox(width: 8, height: 8, child: CircularProgressIndicator(
            strokeWidth: 1.5, color: AppColors.warning)),
      ],
    ]),
  );
}
