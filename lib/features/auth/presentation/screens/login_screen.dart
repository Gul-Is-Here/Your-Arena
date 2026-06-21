import 'dart:io';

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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (role == 'owner'
                                  ? AppColors.accent
                                  : AppColors.primary)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          role == 'owner'
                              ? 'Arena Owner'
                              : role == 'admin'
                                  ? 'Admin'
                                  : 'Player',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: role == 'owner'
                                ? AppColors.accent
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Welcome Back!',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkTextPrimary)),
                      const SizedBox(height: 4),
                      const Text('Sign in to your account',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: AppColors.darkTextSecondary)),
                    ],
                  );
                }),

                const SizedBox(height: 24),

                // ── Demo role switcher ─────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Obx(() => Row(children: [
                        _RolePill(
                          label: 'Customer',
                          icon: Icons.person_rounded,
                          active:
                              controller.selectedRole.value == 'customer',
                          onTap: () => controller.selectRole('customer'),
                        ),
                        _RolePill(
                          label: 'Owner',
                          icon: Icons.stadium_rounded,
                          active: controller.selectedRole.value == 'owner',
                          onTap: () => controller.selectRole('owner'),
                          activeColor: AppColors.accent,
                        ),
                        _RolePill(
                          label: 'Admin',
                          icon: Icons.admin_panel_settings_rounded,
                          active: controller.selectedRole.value == 'admin',
                          onTap: () => controller.selectRole('admin'),
                          activeColor: const Color(0xFF8B5CF6),
                        ),
                      ])),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Demo mode: tap a role to switch',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.darkTextHint),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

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
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500)),
                  ),
                ),

                const SizedBox(height: 24),

                Obx(() => AppButton(
                      label: 'Sign In',
                      onTap: controller.login,
                      isLoading: controller.isLoading.value,
                    )),

                const SizedBox(height: 24),

                // ── Social sign-in (customer/owner only) ──────────────────
                Obx(() {
                  if (controller.selectedRole.value == 'admin') {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      // Divider
                      Row(children: const [
                        Expanded(child: Divider(color: AppColors.darkBorder)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('or continue with',
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: AppColors.darkTextHint)),
                        ),
                        Expanded(child: Divider(color: AppColors.darkBorder)),
                      ]),
                      const SizedBox(height: 16),

                      // Google button
                      Obx(() => _SocialButton(
                            label: 'Continue with Google',
                            icon: _GoogleIcon(),
                            onTap: controller.isLoading.value
                                ? null
                                : controller.loginWithGoogle,
                          )),

                      // Apple button — iOS / macOS only
                      if (Platform.isIOS || Platform.isMacOS) ...[
                        const SizedBox(height: 12),
                        Obx(() => _SocialButton(
                              label: 'Continue with Apple',
                              icon: const Icon(Icons.apple_rounded,
                                  color: AppColors.darkTextPrimary, size: 20),
                              onTap: controller.isLoading.value
                                  ? null
                                  : controller.loginWithApple,
                            )),
                      ],

                      const SizedBox(height: 24),
                    ],
                  );
                }),

                // ── Create account link ───────────────────────────────────
                Center(
                  child: GestureDetector(
                    onTap: controller.goToRegister,
                    child: RichText(
                      text: const TextSpan(children: [
                        TextSpan(
                            text: "Don't have an account? ",
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: AppColors.darkTextSecondary)),
                        TextSpan(
                            text: 'Create One',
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
            ),
          ),
        ),
      ),
    );
  }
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

    // Draw coloured arcs approximating the Google G logo
    final segments = [
      (0.0, 0.5, const Color(0xFF4285F4)),  // blue
      (0.5, 0.75, const Color(0xFF34A853)), // green
      (0.75, 0.875, const Color(0xFFFBBC05)), // yellow
      (0.875, 1.0, const Color(0xFFEA4335)), // red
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

    // White cutout + horizontal bar (simplified G shape)
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(c.dx, c.dy - size.height * 0.1, r * 0.75, size.height * 0.2),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Role pill ─────────────────────────────────────────────────────────────────

class _RolePill extends StatelessWidget {
  const _RolePill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.activeColor = AppColors.primary,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: active
                  ? activeColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: active ? activeColor : Colors.transparent,
                width: 1,
              ),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon,
                  size: 18,
                  color: active ? activeColor : AppColors.darkTextHint),
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: active ? activeColor : AppColors.darkTextHint,
                  )),
            ]),
          ),
        ),
      );
}
