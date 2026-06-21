import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Platform Settings',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ── Platform controls ──────────────────────────────────────────────
          _SectionHeader('Platform Controls'),
          _ToggleTile(
            icon: Icons.calendar_month_rounded,
            title: 'Bookings Enabled',
            subtitle: 'Allow customers to create new bookings',
            rx: ctrl.bookingsEnabled,
            accent: true,
          ),
          _ToggleTile(
            icon: Icons.construction_rounded,
            title: 'Maintenance Mode',
            subtitle: 'Show maintenance banner to all users',
            rx: ctrl.maintenanceMode,
            accent: false,
            dangerOn: true,
          ),
          _ToggleTile(
            icon: Icons.verified_rounded,
            title: 'Require Arena Verification',
            subtitle: 'New arenas need admin approval before going live',
            rx: ctrl.requireArenaVerify,
            accent: true,
          ),
          _ToggleTile(
            icon: Icons.visibility_rounded,
            title: 'Allow Guest Browse',
            subtitle: 'Unregistered users can browse arenas',
            rx: ctrl.allowGuestBrowse,
            accent: true,
          ),

          const SizedBox(height: 16),

          // ── Commission ────────────────────────────────────────────────────
          _SectionHeader('Commission'),
          _CommissionTile(ctrl: ctrl),

          const SizedBox(height: 16),

          // ── About ─────────────────────────────────────────────────────────
          _SectionHeader('About'),
          _InfoTile(
            icon: Icons.info_outline_rounded,
            title: 'App Version',
            value: '1.0.0-beta',
          ),
          _InfoTile(
            icon: Icons.code_rounded,
            title: 'Environment',
            value: 'Phase 0 (Mock Data)',
          ),
          _InfoTile(
            icon: Icons.business_rounded,
            title: 'Platform',
            value: 'Your Arena',
          ),

          const SizedBox(height: 20),

          // ── Logout ────────────────────────────────────────────────────────
          GestureDetector(
            onTap: ctrl.logout,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded,
                      color: AppColors.error, size: 18),
                  SizedBox(width: 8),
                  Text('Sign Out',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: AppColors.error)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title.toUpperCase(),
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 10, fontWeight: FontWeight.w700,
              letterSpacing: 1.2, color: AppColors.darkTextHint)),
    );
  }
}

// ── Toggle tile ───────────────────────────────────────────────────────────────

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.rx,
    required this.accent,
    this.dangerOn = false,
  });
  final IconData icon;
  final String title, subtitle;
  final RxBool rx;
  final bool accent, dangerOn;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final val = rx.value;
      final activeColor = dangerOn && val ? AppColors.error : kAdminAccentLight;

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkBorder, width: 0.5),
        ),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: (val ? activeColor : AppColors.darkTextHint)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: val ? activeColor : AppColors.darkTextHint,
                size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary)),
            Text(subtitle,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextHint)),
          ])),
          Switch(
            value: val,
            onChanged: (v) => rx.value = v,
            activeColor: activeColor,
            inactiveThumbColor: AppColors.darkTextHint,
            inactiveTrackColor: AppColors.darkBorder,
          ),
        ]),
      );
    });
  }
}

// ── Commission tile ───────────────────────────────────────────────────────────

class _CommissionTile extends StatelessWidget {
  const _CommissionTile({required this.ctrl});
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pct = ctrl.commissionPercent.value;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkBorder, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: kAdminAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.percent_rounded,
                  color: kAdminAccentLight, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Platform Commission',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary)),
                Text('Applied to each booking revenue',
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, color: AppColors.darkTextHint)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: kAdminAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$pct%',
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: kAdminAccentLight)),
            ),
          ]),
          const SizedBox(height: 14),
          // Chip row: 0, 3, 5, 8, 10, 15, 20
          Wrap(spacing: 8, children: [0, 3, 5, 8, 10, 15, 20].map((v) {
            final sel = pct == v;
            return GestureDetector(
              onTap: () => ctrl.setCommission(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: sel
                      ? kAdminAccent.withValues(alpha: 0.2)
                      : AppColors.darkBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? kAdminAccentLight : AppColors.darkBorder),
                ),
                child: Text('$v%',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: sel
                            ? kAdminAccentLight
                            : AppColors.darkTextSecondary)),
              ),
            );
          }).toList()),
        ]),
      );
    });
  }
}

// ── Info tile ─────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title, value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(children: [
        Icon(icon, color: AppColors.darkTextHint, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, color: AppColors.darkTextPrimary)),
        ),
        Text(value,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, fontWeight: FontWeight.w600,
                color: AppColors.darkTextSecondary)),
      ]),
    );
  }
}
