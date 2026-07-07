import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/user_model.dart';

class AdminOwnerDetailScreen extends StatelessWidget {
  const AdminOwnerDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final owner = Get.arguments as UserModel;
    final ctrl = Get.find<AdminController>();

    // Get this owner's real arenas from the already-loaded Firestore list
    final ownerArenas =
        ctrl.arenas.where((a) => a.ownerId == owner.uid).toList();

    final isSuspended = owner.status == 'suspended';

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        slivers: [
          // ── App bar with avatar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.darkBg,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.darkTextPrimary),
              onPressed: Get.back,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSuspended
                        ? [
                            AppColors.error.withValues(alpha: 0.7),
                            AppColors.error.withValues(alpha: 0.4)
                          ]
                        : [
                            kAdminAccent.withValues(alpha: 0.7),
                            kAdminAccentLight.withValues(alpha: 0.4)
                          ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                          child: Text(owner.initials,
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white))),
                    ),
                    const SizedBox(height: 8),
                    Text(owner.name,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    if (isSuspended)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('SUSPENDED',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Stats row ──────────────────────────────────────────────
                Row(children: [
                  _StatCard(label: 'Arenas', value: '${ownerArenas.length}'),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'Active',
                      value:
                          '${ownerArenas.where((a) => a.status == 'active').length}'),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'Pending',
                      value:
                          '${ownerArenas.where((a) => a.status == 'pending').length}',
                      accent: true),
                ]),
                const SizedBox(height: 12),

                // ── Contact info ──────────────────────────────────────────
                _SectionCard(title: 'Contact Info', children: [
                  _InfoRow('Phone', owner.phone),
                  _InfoRow('Email', owner.email),
                  _InfoRow('City', owner.city),
                  _InfoRow('Joined', _fmt(owner.createdAt)),
                  _InfoRow('Status', isSuspended ? 'Suspended' : 'Active',
                      valueColor:
                          isSuspended ? AppColors.error : AppColors.primary),
                  if (owner.jazzcashNumber != null)
                    _InfoRow('JazzCash', owner.jazzcashNumber!),
                  if (owner.accountTitle != null)
                    _InfoRow('Acct Title', owner.accountTitle!),
                ]),
                const SizedBox(height: 12),

                // ── Owner's arenas ─────────────────────────────────────────
                if (ownerArenas.isNotEmpty) ...[
                  _SectionCard(
                      title: 'Arenas (${ownerArenas.length})',
                      children: [
                        ...ownerArenas.map((a) => _ArenaTile(arena: a)),
                      ]),
                  const SizedBox(height: 12),
                ],

                // ── Suspend / Reactivate ──────────────────────────────────
                GestureDetector(
                  onTap: () => isSuspended
                      ? _showReactivateDialog(context, ctrl, owner)
                      : _showSuspendDialog(context, ctrl, owner),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isSuspended
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: isSuspended
                              ? AppColors.primary.withValues(alpha: 0.4)
                              : AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSuspended
                              ? Icons.play_circle_rounded
                              : Icons.block_rounded,
                          color:
                              isSuspended ? AppColors.primary : AppColors.error,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isSuspended ? 'Reactivate Owner' : 'Suspend Owner',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isSuspended
                                  ? AppColors.primary
                                  : AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year.toString().substring(2)}';

  void _showSuspendDialog(
      BuildContext context, AdminController ctrl, UserModel owner) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Suspend Owner?',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text(
          '${owner.name}\'s account will be suspended and all their arenas hidden.',
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(
            onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.suspendOwner(owner.uid),
          child: const Text('Suspend',
              style: TextStyle(
                  color: AppColors.error, fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }

  void _showReactivateDialog(
      BuildContext context, AdminController ctrl, UserModel owner) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Reactivate Owner?',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text('${owner.name}\'s account will be restored.',
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(
            onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.reactivateOwner(owner.uid),
          child: const Text('Reactivate',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }
}

// ── Arena tile ───────────────────────────────────────────────────────────────

class _ArenaTile extends StatelessWidget {
  const _ArenaTile({required this.arena});
  final ArenaModel arena;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = switch (arena.status) {
      'active' => ('Active', AppColors.primary),
      'pending' => ('Pending', AppColors.warning),
      'suspended' => ('Suspended', AppColors.error),
      _ => ('Unknown', AppColors.darkTextHint),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.darkBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(sportIcon(arena.courts.isNotEmpty ? arena.courts.first.sport : ''),
            color: kAdminAccentLight, size: 18),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(arena.name,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          Text('${arena.area}, ${arena.city}',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppColors.darkTextHint)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(statusLabel,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: statusColor)),
        ),
      ]),
    );
  }
}

// ── Shared widgets ───────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.label, required this.value, this.accent = false});
  final String label, value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: accent
              ? kAdminAccent.withValues(alpha: 0.12)
              : AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: accent
                  ? kAdminAccent.withValues(alpha: 0.3)
                  : AppColors.darkBorder),
        ),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color:
                      accent ? kAdminAccentLight : AppColors.darkTextPrimary)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppColors.darkTextHint)),
        ]),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.valueColor});
  final String label, value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 80,
          child: Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.darkTextSecondary)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.darkTextPrimary)),
        ),
      ]),
    );
  }
}
