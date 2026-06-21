import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class AdminOwnerDetailScreen extends StatelessWidget {
  const AdminOwnerDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final owner = Get.arguments as MockOwner;
    final ctrl  = Get.find<AdminController>();

    final ownerArenas = mockArenas.where((a) => a.ownerId == owner.id).toList();
    final ownerBookings = mockBookings
        .where((b) => ownerArenas.any((a) => a.id == b.arena.id))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final totalRevenue = ownerBookings
        .where((b) => b.status == 'confirmed')
        .fold<double>(0, (s, b) => s + b.totalPrice);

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
                        ? [AppColors.error.withValues(alpha: 0.7),
                           AppColors.error.withValues(alpha: 0.4)]
                        : [kAdminAccent.withValues(alpha: 0.7),
                           kAdminAccentLight.withValues(alpha: 0.4)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Text(owner.initials,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 22, fontWeight: FontWeight.w700,
                              color: Colors.white))),
                    ),
                    const SizedBox(height: 8),
                    Text(owner.name,
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 18, fontWeight: FontWeight.w700,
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
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 9, fontWeight: FontWeight.w700,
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
                  _StatCard(label: 'Arenas',   value: '${ownerArenas.length}'),
                  const SizedBox(width: 10),
                  _StatCard(label: 'Bookings',  value: '${ownerBookings.length}'),
                  const SizedBox(width: 10),
                  _StatCard(
                    label: 'Revenue',
                    value: 'PKR ${(totalRevenue / 1000).toStringAsFixed(1)}k',
                    accent: true,
                  ),
                ]),
                const SizedBox(height: 12),

                // ── Contact info ──────────────────────────────────────────
                _SectionCard(title: 'Contact Info', children: [
                  _Row('Phone',  owner.phone),
                  _Row('Email',  owner.email),
                  _Row('City',   owner.city),
                  _Row('Joined', _fmt(owner.joinedAt)),
                  _Row('Status', isSuspended ? 'Suspended' : 'Active',
                      valueColor: isSuspended
                          ? AppColors.error
                          : AppColors.primary),
                ]),
                const SizedBox(height: 12),

                // ── Owner's arenas ─────────────────────────────────────────
                if (ownerArenas.isNotEmpty) ...[
                  _SectionCard(title: 'Arenas (${ownerArenas.length})', children: [
                    ...ownerArenas.map((a) {
                      final (statusLabel, statusColor) = switch (a.status) {
                        'active'    => ('Active',    AppColors.primary),
                        'pending'   => ('Pending',   AppColors.warning),
                        'suspended' => ('Suspended', AppColors.error),
                        _           => ('Unknown',   AppColors.darkTextHint),
                      };
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.darkBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [
                          Icon(sportIcon(a.sport),
                              color: kAdminAccentLight, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(a.name,
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 12, fontWeight: FontWeight.w600,
                                    color: AppColors.darkTextPrimary)),
                            Text('${a.area}, ${a.city}',
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 10, color: AppColors.darkTextHint)),
                          ])),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(statusLabel,
                                style: TextStyle(fontFamily: 'Poppins',
                                    fontSize: 9, fontWeight: FontWeight.w700,
                                    color: statusColor)),
                          ),
                        ]),
                      );
                    }),
                  ]),
                  const SizedBox(height: 12),
                ],

                // ── Recent bookings ────────────────────────────────────────
                if (ownerBookings.isNotEmpty) ...[
                  _SectionCard(
                    title: 'Recent Bookings (${ownerBookings.length})',
                    children: [
                      ...ownerBookings.take(5).map((b) {
                        final aName = b.arena.name;

                        final (sl, sc) = switch (b.status) {
                          'confirmed' => ('Confirmed', AppColors.primary),
                          'pending'   => ('Pending',   AppColors.warning),
                          'cancelled' => ('Cancelled', AppColors.error),
                          _           => ('Unknown',   AppColors.darkTextHint),
                        };
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.darkBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(children: [
                            Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(aName,
                                  style: const TextStyle(fontFamily: 'Poppins',
                                      fontSize: 12, fontWeight: FontWeight.w600,
                                      color: AppColors.darkTextPrimary)),
                              Text(_fmt(b.date),
                                  style: const TextStyle(fontFamily: 'Poppins',
                                      fontSize: 10, color: AppColors.darkTextHint)),
                            ])),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                              Text('PKR ${b.totalPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(fontFamily: 'Poppins',
                                      fontSize: 11, fontWeight: FontWeight.w700,
                                      color: AppColors.darkTextPrimary)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: sc.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(sl,
                                    style: TextStyle(fontFamily: 'Poppins',
                                        fontSize: 9, fontWeight: FontWeight.w700,
                                        color: sc)),
                              ),
                            ]),
                          ]),
                        );
                      }),
                    ],
                  ),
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
                          color: isSuspended ? AppColors.primary : AppColors.error,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isSuspended ? 'Reactivate Owner' : 'Suspend Owner',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 14, fontWeight: FontWeight.w700,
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
      BuildContext context, AdminController ctrl, MockOwner owner) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Suspend Owner?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text(
          '${owner.name}\'s account will be suspended and all their arenas hidden.',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.suspendOwner(owner.id),
          child: const Text('Suspend',
              style: TextStyle(color: AppColors.error,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }

  void _showReactivateDialog(
      BuildContext context, AdminController ctrl, MockOwner owner) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Reactivate Owner?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text('${owner.name}\'s account will be restored.',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.reactivateOwner(owner.id),
          child: const Text('Reactivate',
              style: TextStyle(color: AppColors.primary,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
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
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 16, fontWeight: FontWeight.w700,
                  color: accent ? kAdminAccentLight : AppColors.darkTextPrimary)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 10, color: AppColors.darkTextHint)),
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
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 13, fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.valueColor});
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
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextSecondary)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.darkTextPrimary)),
        ),
      ]),
    );
  }
}
