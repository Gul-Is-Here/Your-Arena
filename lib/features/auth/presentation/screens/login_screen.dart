import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/validators.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: controller.loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Back
                GestureDetector(
                  onTap: Get.back,
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.darkTextPrimary, size: 20),
                  ),
                ),
                const SizedBox(height: 28),

                // Header
                Obx(() {
                  final role = controller.selectedRole.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (role == 'owner' ? AppColors.accent : AppColors.primary).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          role == 'owner' ? 'Arena Owner' : role == 'admin' ? 'Admin' : 'Player',
                          style: TextStyle(
                            fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600,
                            color: role == 'owner' ? AppColors.accent : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Welcome Back!',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 26,
                            fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 4),
                      const Text('Sign in to your account',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextSecondary)),
                    ],
                  );
                }),

                const SizedBox(height: 32),

                AppTextField(
                  controller: controller.emailCtrl,
                  label: 'Email Address',
                  hint: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),

                AppTextField.password(
                  controller: controller.passwordCtrl,
                  label: 'Password',
                  showPassword: controller.showPasswordNotifier,
                  validator: Validators.password,
                ),
                const SizedBox(height: 8),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: controller.goToForgotPassword,
                    child: const Text('Forgot Password?',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                          color: AppColors.primary, fontWeight: FontWeight.w500)),
                  ),
                ),

                const SizedBox(height: 24),

                Obx(() => AppButton(
                  label: 'Sign In',
                  onTap: controller.login,
                  isLoading: controller.isLoading.value,
                )),

                const SizedBox(height: 32),

                // Divider
                Row(children: [
                  const Expanded(child: Divider(color: AppColors.darkBorder)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('or', style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, color: AppColors.darkTextHint)),
                  ),
                  const Expanded(child: Divider(color: AppColors.darkBorder)),
                ]),

                const SizedBox(height: 24),

                // Create account
                Center(
                  child: GestureDetector(
                    onTap: controller.goToRegister,
                    child: RichText(
                      text: const TextSpan(children: [
                        TextSpan(text: "Don't have an account? ",
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                              color: AppColors.darkTextSecondary)),
                        TextSpan(text: 'Create One',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                              fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
