import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';

class RoleSelectionScreen extends GetView<AuthController> {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              const Text(
                'Welcome to\nYourArena',
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 30,
                  fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'How would you like to use the app?',
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 15,
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: 40),

              // Player card
              _RoleCard(
                gradient: AppColors.primaryGradient,
                icon: Icons.sports_rounded,
                title: "I'm a Player",
                subtitle: 'Find and book arenas near you',
                features: const ['Browse 100+ arenas', 'Easy online booking', 'QR check-in'],
                onTap: () {
                  controller.selectRole('customer');
                  Get.toNamed(AppRoutes.login);
                },
              ),

              const SizedBox(height: 16),

              // Owner card
              _RoleCard(
                gradient: AppColors.accentGradient,
                icon: Icons.business_center_rounded,
                title: "I'm an Arena Owner",
                subtitle: 'List your arena and manage bookings',
                features: const ['List your arena', 'Manage bookings', 'Track earnings'],
                onTap: () {
                  controller.selectRole('owner');
                  Get.toNamed(AppRoutes.login);
                },
              ),

              const Spacer(),
              Center(
                child: TextButton(
                  onPressed: () {
                    controller.selectRole('admin');
                    Get.toNamed(AppRoutes.login);
                  },
                  child: const Text(
                    'Admin Login',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.darkTextHint,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.gradient, required this.icon, required this.title,
    required this.subtitle, required this.features, required this.onTap,
  });
  final LinearGradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> features;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withValues(alpha: 0.3),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left icon
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 18,
                  fontWeight: FontWeight.w700, color: Colors.white,
                )),
                Text(subtitle, style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.8),
                )),
                const SizedBox(height: 10),
                ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 13),
                      const SizedBox(width: 6),
                      Text(f, style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 11,
                        color: Colors.white, fontWeight: FontWeight.w500,
                      )),
                    ],
                  ),
                )),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
        ],
      ),
    ),
  );
}
