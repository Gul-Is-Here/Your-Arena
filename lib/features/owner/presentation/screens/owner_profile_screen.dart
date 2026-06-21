import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';

class OwnerProfileScreen extends StatelessWidget {
  const OwnerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
      ),
      body: Obx(() {
        final owner = ctrl.owner.value;
        return SingleChildScrollView(
          child: Column(children: [
            // ── Avatar + name ───────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
              decoration: const BoxDecoration(
                color: AppColors.darkCard,
                border: Border(
                    bottom: BorderSide(color: AppColors.darkBorder, width: 0.5)),
              ),
              child: Column(children: [
                Container(
                  width: 80, height: 80,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.accent, Color(0xFFFF8C5A)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text(owner.initials,
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 28, fontWeight: FontWeight.w700,
                        color: Colors.white))),
                ),
                const SizedBox(height: 14),
                Text(owner.name,
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 20, fontWeight: FontWeight.w700,
                      color: AppColors.darkTextPrimary)),
                const SizedBox(height: 2),
                Text(owner.email,
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: AppColors.darkTextHint)),
                const SizedBox(height: 2),
                Text(owner.city,
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: AppColors.darkTextHint)),
                const SizedBox(height: 12),
                // Owner badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.4)),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.stadium_rounded,
                        color: AppColors.accent, size: 13),
                    SizedBox(width: 5),
                    Text('Arena Owner',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: AppColors.accent)),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // ── Stats strip ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                _StatBox(
                  label: 'Arenas',
                  value: '${owner.arenas.length}',
                  icon: Icons.stadium_rounded,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 10),
                _StatBox(
                  label: 'Bookings',
                  value: '${ctrl.allOwnerBookings.length}',
                  icon: Icons.book_online_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                _StatBox(
                  label: 'Earnings',
                  value: CurrencyFormatter.compact(ctrl.totalEarnings),
                  icon: Icons.payments_rounded,
                  color: const Color(0xFF10B981),
                ),
              ]),
            ),

            const SizedBox(height: 20),

            // ── Account section ─────────────────────────────────────────────
            _SectionHeader('Account'),
            _MenuTile(
              icon: Icons.person_rounded,
              label: 'Personal Info',
              subtitle: owner.name,
              onTap: () {},
            ),
            _MenuTile(
              icon: Icons.phone_rounded,
              label: 'Phone Number',
              subtitle: owner.phone,
              onTap: () {},
            ),
            _MenuTile(
              icon: Icons.email_rounded,
              label: 'Email',
              subtitle: owner.email,
              onTap: () {},
            ),

            const SizedBox(height: 8),

            // ── Payment section ─────────────────────────────────────────────
            _SectionHeader('Payment'),
            _MenuTile(
              icon: Icons.account_balance_wallet_rounded,
              label: 'JazzCash / EasyPaisa',
              subtitle: 'Manage payout account',
              onTap: () {},
            ),
            _MenuTile(
              icon: Icons.receipt_long_rounded,
              label: 'Payout History',
              subtitle: 'View all payouts',
              onTap: () => ctrl.goToEarnings(),
            ),

            const SizedBox(height: 8),

            // ── Support section ─────────────────────────────────────────────
            _SectionHeader('Support & Legal'),
            _MenuTile(
              icon: Icons.help_outline_rounded,
              label: 'Help Center',
              onTap: () {},
            ),
            _MenuTile(
              icon: Icons.policy_rounded,
              label: 'Terms & Conditions',
              onTap: () {},
            ),
            _MenuTile(
              icon: Icons.privacy_tip_rounded,
              label: 'Privacy Policy',
              onTap: () {},
            ),

            const SizedBox(height: 8),

            // ── Danger zone ─────────────────────────────────────────────────
            _SectionHeader(''),
            _MenuTile(
              icon: Icons.logout_rounded,
              label: 'Log Out',
              iconColor: AppColors.error,
              labelColor: AppColors.error,
              showChevron: false,
              onTap: () => _confirmLogout(context, ctrl),
            ),

            const SizedBox(height: 32),
          ]),
        );
      }),
    );
  }

  void _confirmLogout(BuildContext context, OwnerController ctrl) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: const Text('Log Out',
          style: TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
        content: const Text(
            'Are you sure you want to log out?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel',
              style: TextStyle(fontFamily: 'Poppins',
                  color: AppColors.darkTextSecondary)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              ctrl.logout();
            },
            child: const Text('Log Out',
              style: TextStyle(fontFamily: 'Poppins',
                  color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label, required this.value,
    required this.icon, required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(value,
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 15, fontWeight: FontWeight.w700, color: color)),
        Text(label,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 10, color: AppColors.darkTextHint)),
      ]),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(title.toUpperCase(),
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 10, fontWeight: FontWeight.w700,
            color: AppColors.darkTextHint, letterSpacing: 1)),
    ),
  );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.iconColor = AppColors.accent,
    this.labelColor = AppColors.darkTextPrimary,
    this.showChevron = true,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final Color iconColor;
  final Color labelColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 1),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        border: Border(
          bottom: BorderSide(color: AppColors.darkBorder.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 13, fontWeight: FontWeight.w500,
                color: labelColor)),
          if (subtitle != null)
            Text(subtitle!,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
        ])),
        if (showChevron)
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.darkTextHint, size: 20),
      ]),
    ),
  );
}
