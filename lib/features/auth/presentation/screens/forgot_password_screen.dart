import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/validators.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';

class ForgotPasswordScreen extends GetView<AuthController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Obx(() => controller.emailSent.value
              ? _SuccessState(email: controller.emailCtrl.text)
              : _FormState(controller: controller)),
        ),
      ),
    );
  }
}

class _FormState extends StatelessWidget {
  const _FormState({required this.controller});
  final AuthController controller;

  @override
  Widget build(BuildContext context) => Form(
    key: controller.forgotFormKey,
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
        const Text('Reset Password',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 26,
              fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
        const SizedBox(height: 8),
        const Text("Enter your email and we'll send a reset link.",
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextSecondary)),
        const SizedBox(height: 32),
        AppTextField(
          controller: controller.emailCtrl,
          label: 'Email Address',
          hint: 'you@example.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
        ),
        const SizedBox(height: 24),
        Obx(() => AppButton(
          label: 'Send Reset Link',
          onTap: controller.sendPasswordReset,
          isLoading: controller.isLoading.value,
        )),
      ],
    ),
  );
}

class _SuccessState extends StatelessWidget {
  const _SuccessState({required this.email});
  final String email;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.mark_email_read_rounded,
            color: AppColors.primary, size: 44),
      ),
      const SizedBox(height: 24),
      const Text('Email Sent!',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 24,
            fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
      const SizedBox(height: 8),
      Text(
        'We sent a password reset link to\n$email',
        textAlign: TextAlign.center,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
            color: AppColors.darkTextSecondary, height: 1.6),
      ),
      const SizedBox(height: 32),
      AppButton.outline(label: 'Back to Login', onTap: Get.back),
    ],
  );
}
