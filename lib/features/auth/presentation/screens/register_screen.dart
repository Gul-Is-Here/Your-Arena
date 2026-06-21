import 'dart:io';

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
          child: Obx(() {
            final isAdmin = controller.selectedRole.value == 'admin';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Back button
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
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary)),
                const SizedBox(height: 4),
                const Text('Fill in your details to get started',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: AppColors.darkTextSecondary)),

                const SizedBox(height: 28),

                // ── Admin gate ────────────────────────────────────────────
                if (isAdmin) ...[
                  _AdminGate(onSignIn: controller.goToLogin),
                  const SizedBox(height: 40),
                ]

                // ── Registration form ─────────────────────────────────────
                else ...[
                  Form(
                    key: controller.registerFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                          validator: (v) => Validators.confirmPassword(
                              v, controller.passwordCtrl.text),
                        ),

                        const SizedBox(height: 8),
                        const Text(
                          'By creating an account you agree to our Terms of Service and Privacy Policy.',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.darkTextHint,
                              height: 1.5),
                        ),
                        const SizedBox(height: 24),

                        // Primary CTA
                        AppButton(
                          label: 'Create Account',
                          onTap: controller.register,
                          isLoading: controller.isLoading.value,
                        ),

                        const SizedBox(height: 24),

                        // ── Social sign-in ────────────────────────────────
                        Row(children: const [
                          Expanded(
                              child: Divider(color: AppColors.darkBorder)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('or sign up with',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    color: AppColors.darkTextHint)),
                          ),
                          Expanded(
                              child: Divider(color: AppColors.darkBorder)),
                        ]),

                        const SizedBox(height: 16),

                        _SocialButton(
                          label: 'Continue with Google',
                          icon: const _GoogleIcon(),
                          onTap: controller.isLoading.value
                              ? null
                              : controller.loginWithGoogle,
                        ),

                        if (Platform.isIOS || Platform.isMacOS) ...[
                          const SizedBox(height: 12),
                          _SocialButton(
                            label: 'Continue with Apple',
                            icon: const Icon(Icons.apple_rounded,
                                color: AppColors.darkTextPrimary, size: 20),
                            onTap: controller.isLoading.value
                                ? null
                                : controller.loginWithApple,
                          ),
                        ],

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Sign in link
                  Center(
                    child: GestureDetector(
                      onTap: controller.goToLogin,
                      child: RichText(
                        text: const TextSpan(children: [
                          TextSpan(
                              text: 'Already have an account? ',
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  color: AppColors.darkTextSecondary)),
                          TextSpan(
                              text: 'Sign In',
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ── Admin gate card ───────────────────────────────────────────────────────────

class _AdminGate extends StatelessWidget {
  const _AdminGate({required this.onSignIn});
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  color: Color(0xFF8B5CF6), size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'Admin accounts are\nassigned by the platform',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Admin access cannot be created through this screen. '
              'Contact your platform administrator to get your credentials.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.darkTextSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Go to Sign In',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

// ── Social sign-in button ─────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.5 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 10),
                Text(label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkTextPrimary,
                    )),
              ],
            ),
          ),
        ),
      );
}

// ── Google "G" icon ───────────────────────────────────────────────────────────

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _GoogleIconPainter()),
      );
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    final segments = [
      (0.0, 0.5, const Color(0xFF4285F4)),
      (0.5, 0.75, const Color(0xFF34A853)),
      (0.75, 0.875, const Color(0xFFFBBC05)),
      (0.875, 1.0, const Color(0xFFEA4335)),
    ];

    for (final seg in segments) {
      final paint = Paint()
        ..color = seg.$3
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.18;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.75),
        seg.$1 * 2 * 3.14159,
        (seg.$2 - seg.$1) * 2 * 3.14159,
        false,
        paint,
      );
    }

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
          c.dx, c.dy - size.height * 0.1, r * 0.75, size.height * 0.2),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── City dropdown ─────────────────────────────────────────────────────────────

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
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkTextSecondary)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selected,
            hint: const Text('Select your city',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.darkTextHint)),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.location_city_rounded,
                  size: 18, color: AppColors.darkTextHint),
              filled: true,
              fillColor: AppColors.darkCard,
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
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            dropdownColor: AppColors.darkCard,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.darkTextPrimary),
            items: AppConstants.pakistanCities
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              setState(() => _selected = v);
              widget.controller.selectedCity.value = v ?? '';
            },
            validator: (v) => v == null ? 'Please select your city' : null,
          ),
        ],
      );
}
