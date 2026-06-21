import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  // Mock user data — Phase 5: load from Firestore
  static const _name  = 'Ahmed Khan';
  static const _email = 'ahmed.khan@gmail.com';
  static const _phone = '03001234567';
  static const _city  = 'Karachi';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                decoration: const BoxDecoration(
                  gradient: AppColors.darkBgGradient,
                ),
                child: Column(children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 84, height: 84,
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient, shape: BoxShape.circle,
                        ),
                        child: const Center(child: Text('AK', style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 28,
                          fontWeight: FontWeight.w700, color: Colors.white))),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.editProfile),
                        child: Container(
                          width: 26, height: 26,
                          decoration: const BoxDecoration(
                            color: AppColors.darkCard, shape: BoxShape.circle),
                          child: const Icon(Icons.edit_rounded,
                              color: AppColors.primary, size: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(_name, style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
                  const SizedBox(height: 4),
                  const Text(_email, style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: AppColors.darkTextHint)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Player', style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ]),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  // Stats row
                  Row(children: [
                    _StatCard('12', 'Bookings'),
                    const SizedBox(width: 10),
                    _StatCard('5', 'Favorites'),
                    const SizedBox(width: 10),
                    _StatCard('4', 'Reviews'),
                  ]),
                  const SizedBox(height: 20),

                  // Account info
                  _SectionCard('Account Information', children: [
                    _InfoTile(Icons.person_outline_rounded, 'Full Name', _name),
                    _InfoTile(Icons.email_outlined, 'Email', _email),
                    _InfoTile(Icons.phone_outlined, 'Phone', _phone),
                    _InfoTile(Icons.location_city_rounded, 'City', _city),
                  ]),
                  const SizedBox(height: 14),

                  // Quick actions
                  _SectionCard('Quick Actions', children: [
                    _ActionTile(Icons.favorite_rounded, 'My Favorites', AppColors.accent,
                        () => Get.toNamed(AppRoutes.favorites)),
                    _ActionTile(Icons.notifications_outlined, 'Notifications', AppColors.info,
                        () => Get.toNamed(AppRoutes.customerNotifications)),
                    _ActionTile(Icons.help_outline_rounded, 'Help & Support', AppColors.primary,
                        () {}),
                  ]),
                  const SizedBox(height: 14),

                  // Danger zone
                  _SectionCard('Account', children: [
                    _ActionTile(Icons.logout_rounded, 'Sign Out', AppColors.error,
                      () => Get.find<AuthController>().logout()),
                  ]),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _StatCard(String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 20,
            fontWeight: FontWeight.w700, color: AppColors.primary)),
        Text(label, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 11, color: AppColors.darkTextHint)),
      ]),
    ),
  );

  Widget _SectionCard(String title, {required List<Widget> children}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8),
        child: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
            fontWeight: FontWeight.w600, color: AppColors.darkTextSecondary)),
      ),
      Container(
        decoration: BoxDecoration(color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.darkBorder, width: 0.5)),
        child: Column(children: List.generate(children.length, (i) => Column(children: [
          children[i],
          if (i < children.length - 1)
            const Divider(color: AppColors.darkBorder, height: 1, indent: 48),
        ]))),
      ),
    ],
  );

  Widget _InfoTile(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(children: [
      Icon(icon, color: AppColors.primary, size: 18),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 10, color: AppColors.darkTextHint)),
        Text(value, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 13, color: AppColors.darkTextPrimary)),
      ]),
    ]),
  );

  Widget _ActionTile(IconData icon, String label, Color color, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(width: 32, height: 32,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16)),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextPrimary)),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: AppColors.darkTextHint, size: 18),
        ]),
      ),
    );
}
