import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/constants/app_constants.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/validators.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';

class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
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

                const Text('Create Account',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 26,
                      fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
                const SizedBox(height: 4),
                const Text('Fill in your details to get started',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextSecondary)),

                const SizedBox(height: 28),

                AppTextField(
                  controller: controller.nameCtrl,
                  label: 'Full Name',
                  hint: 'Ahmed Khan',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 14),

                AppTextField(
                  controller: controller.emailCtrl,
                  label: 'Email Address',
                  hint: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),

                AppTextField.phone(
                  controller: controller.phoneCtrl,
                  label: 'Phone Number',
                  validator: Validators.phone,
                ),
                const SizedBox(height: 14),

                // City dropdown
                _CityDropdown(controller: controller),
                const SizedBox(height: 14),

                AppTextField.password(
                  controller: controller.passwordCtrl,
                  label: 'Password',
                  showPassword: controller.showPasswordNotifier,
                  validator: Validators.password,
                ),
                const SizedBox(height: 14),

                AppTextField.password(
                  controller: controller.confirmCtrl,
                  label: 'Confirm Password',
                  showPassword: controller.showConfirmNotifier,
                  validator: (v) => Validators.confirmPassword(v, controller.passwordCtrl.text),
                ),

                const SizedBox(height: 8),
                const Text(
                  'By creating an account you agree to our Terms of Service and Privacy Policy.',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.darkTextHint, height: 1.5),
                ),
                const SizedBox(height: 24),

                Obx(() => AppButton(
                  label: 'Create Account',
                  onTap: controller.register,
                  isLoading: controller.isLoading.value,
                )),

                const SizedBox(height: 24),
                Center(
                  child: GestureDetector(
                    onTap: controller.goToLogin,
                    child: RichText(
                      text: const TextSpan(children: [
                        TextSpan(text: 'Already have an account? ',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                              color: AppColors.darkTextSecondary)),
                        TextSpan(text: 'Sign In',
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

class _CityDropdown extends StatefulWidget {
  const _CityDropdown({required this.controller});
  final AuthController controller;

  @override
  State<_CityDropdown> createState() => _CityDropdownState();
}

class _CityDropdownState extends State<_CityDropdown> {
  String? _selected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('City',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
            fontWeight: FontWeight.w500, color: AppColors.darkTextSecondary)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: _selected,
        hint: const Text('Select your city',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextHint)),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.location_city_rounded,
              size: 18, color: AppColors.darkTextHint),
          filled: true, fillColor: AppColors.darkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        dropdownColor: AppColors.darkCard,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.darkTextPrimary),
        items: AppConstants.pakistanCities.map((c) => DropdownMenuItem(
          value: c,
          child: Text(c),
        )).toList(),
        onChanged: (v) {
          setState(() => _selected = v);
          widget.controller.selectedCity.value = v ?? '';
        },
        validator: (v) => v == null ? 'Please select your city' : null,
      ),
    ],
  );
}
