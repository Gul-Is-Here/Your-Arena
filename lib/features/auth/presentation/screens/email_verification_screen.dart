import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class EmailVerificationScreen extends GetView<AuthController> {
  const EmailVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = (Get.arguments as Map?)?['email'] ?? controller.emailCtrl.text;
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              GestureDetector(
                onTap: Get.back,
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.darkBorder)),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.darkTextPrimary, size: 20),
                ),
              ),
              const SizedBox(height: 28),
              const Text('Verify Your Email',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 26,
                    fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
              const SizedBox(height: 8),
              Text('We sent a link to\n$email',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkTextSecondary, height: 1.5)),
              const SizedBox(height: 32),

              // Steps card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.darkBorder, width: 0.5),
                ),
                child: Column(
                  children: [
                    _Step(number: '1', text: 'Check your email inbox'),
                    _Step(number: '2', text: 'Click the verification link'),
                    _Step(number: '3', text: 'Come back to this screen'),
                    _Step(number: '4', text: "Tap 'Continue' below", isLast: true),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Obx(() => AppButton(
                label: "I've Verified — Continue",
                onTap: controller.checkVerification,
                isLoading: controller.isLoading.value,
              )),
              const SizedBox(height: 14),
              Obx(() => AppButton.outline(
                label: 'Resend Verification Email',
                onTap: controller.isLoading.value
                    ? null
                    : controller.resendVerificationEmail,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text, this.isLast = false});
  final String number;
  final String text;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
    child: Row(
      children: [
        Container(
          width: 28, height: 28,
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient, shape: BoxShape.circle,
          ),
          child: Center(child: Text(number, style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 12,
            fontWeight: FontWeight.w700, color: Colors.white,
          ))),
        ),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextPrimary,
        )),
      ],
    ),
  );
}
