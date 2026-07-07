import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/widgets/arena_image.dart';

class AdminArenaDetailScreen extends StatelessWidget {
  const AdminArenaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arena = Get.arguments as ArenaModel;
    final ctrl  = Get.find<AdminController>();

    // Bookings are still mock — will show 0 for Firestore arenas until Phase 5
    const totalRevenue    = 0.0;
    const avgBookingValue = 0.0;
    const confirmedCount  = 0;
    const pendingCount    = 0;
    const cancelledCount  = 0;
    const totalCount      = 0;

    final isPending = arena.status == 'pending';

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      // Sticky approve/reject bar for pending arenas
      bottomNavigationBar: isPending ? _ApprovalBar(arena: arena, ctrl: ctrl) : null,
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.darkBg,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.darkTextPrimary),
              onPressed: Get.back,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Cover image (full-bleed behind gradient overlay)
                  ArenaImage(
                    arena: arena,
                    height: 180,
                    borderRadius: BorderRadius.zero,
                    iconSize: 60,
                    iconOpacity: 0.15,
                  ),
                  // Colour gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: switch (arena.status) {
                          'pending'   => [AppColors.warning.withValues(alpha: 0.55),
                                          AppColors.warning.withValues(alpha: 0.25)],
                          'suspended' => [AppColors.error.withValues(alpha: 0.55),
                                          AppColors.error.withValues(alpha: 0.25)],
                          _           => [kAdminAccent.withValues(alpha: 0.6),
                                          kAdminAccentLight.withValues(alpha: 0.3)],
                        },
                      ),
                    ),
                  ),
                  // Title info centred over the image
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 36),
                      Container(
                        width: 68, height: 68,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(sportIcon(arena.sport),
                            color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 10),
                      Text(arena.name,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      Text('${arena.area}, ${arena.city}',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.8))),
                      const SizedBox(height: 6),
                      _StatusBadge(arena.status),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, isPending ? 100 : 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Pending notice ────────────────────────────────────────────
                if (isPending) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.4)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.pending_actions_rounded,
                          color: AppColors.warning, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('Awaiting your approval',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 13, fontWeight: FontWeight.w700,
                                  color: AppColors.warning)),
                          const Text(
                              'Review all details below carefully before approving.',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 11, color: AppColors.warning)),
                        ]),
                      ),
                    ]),
                  ),
                ],

                // ── Revenue & booking stats ───────────────────────────────────
                _SectionCard(
                  title: 'Revenue & Bookings',
                  titleIcon: Icons.bar_chart_rounded,
                  children: [
                    // Revenue highlight
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            kAdminAccent.withValues(alpha: 0.25),
                            kAdminAccentLight.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: kAdminAccent.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('Total Revenue',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 11, color: kAdminAccentLight)),
                        const SizedBox(height: 2),
                        Text(
                          'PKR ${totalRevenue.toStringAsFixed(0)}',
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 22, fontWeight: FontWeight.w800,
                              color: Colors.white),
                        ),
                        Text(
                          'Avg PKR ${avgBookingValue.toStringAsFixed(0)} per booking',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.6)),
                        ),
                      ]),
                    ),
                    // Booking breakdown
                    Row(children: [
                      _BookingStatChip(
                        label: 'Total',
                        count: totalCount,
                        color: AppColors.darkTextSecondary,
                      ),
                      const SizedBox(width: 8),
                      _BookingStatChip(
                        label: 'Confirmed',
                        count: confirmedCount,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      _BookingStatChip(
                        label: 'Pending',
                        count: pendingCount,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      _BookingStatChip(
                        label: 'Cancelled',
                        count: cancelledCount,
                        color: AppColors.error,
                      ),
                    ]),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text('Booking history coming soon',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, color: AppColors.darkTextHint)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Arena info ──────────────────────────────────────────────
                _SectionCard(
                  title: 'Arena Info',
                  titleIcon: Icons.stadium_rounded,
                  children: [
                    _Row('Sport',    arena.sport),
                    _Row('Address',  arena.address),
                    _Row('Hours',    '${arena.openHour}:00 – ${arena.closeHour}:00'),
                    _Row('Courts',   '${arena.courts.length} court(s)'),
                    _Row('Rating',   '${arena.rating} ★  (${arena.reviewCount} reviews)'),
                    _Row('Min Price','PKR ${arena.minPrice.toStringAsFixed(0)}/hr'),
                    _Row('Max Price','PKR ${arena.maxPrice.toStringAsFixed(0)}/hr'),
                    _Row('Verified', arena.isVerified ? 'Yes ✓' : 'No',
                        valueColor: arena.isVerified
                            ? AppColors.primary
                            : AppColors.warning),
                    if (arena.description.isNotEmpty) ...[
                      const Divider(height: 16, color: AppColors.darkBorder),
                      Text(arena.description,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, color: AppColors.darkTextSecondary,
                              height: 1.5)),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // ── Owner info ──────────────────────────────────────────────
                _SectionCard(
                  title: 'Owner Details',
                  titleIcon: Icons.person_rounded,
                  children: [
                    _Row('Name',          arena.ownerName),
                    _Row('Phone',         arena.ownerPhone),
                    _Row('JazzCash No.',  arena.jazzcashNumber),
                    _Row('Account Title', arena.accountTitle),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Facilities ──────────────────────────────────────────────
                _SectionCard(
                  title: 'Facilities',
                  titleIcon: Icons.checklist_rounded,
                  children: [
                    arena.facilities.isEmpty
                        ? const Text('None listed',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: 12, color: AppColors.darkTextHint))
                        : Wrap(
                            spacing: 6, runSpacing: 6,
                            children: arena.facilities.map((f) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: kAdminAccent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: kAdminAccent.withValues(alpha: 0.3)),
                              ),
                              child: Text(f,
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: kAdminAccentLight)),
                            )).toList(),
                          ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Courts ─────────────────────────────────────────────────
                _SectionCard(
                  title: 'Courts (${arena.courts.length})',
                  titleIcon: Icons.grid_view_rounded,
                  children: [
                    ...arena.courts.map((c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.darkBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: kAdminAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(sportIcon(c.sport),
                              color: kAdminAccentLight, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(c.name,
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 12, fontWeight: FontWeight.w600,
                                    color: AppColors.darkTextPrimary)),
                            Text(c.sport,
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 10, color: AppColors.darkTextHint)),
                          ]),
                        ),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                          Text('PKR ${c.pricePerHour.toStringAsFixed(0)}/hr',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 12, fontWeight: FontWeight.w700,
                                  color: kAdminAccentLight)),
                          Text('${c.capacity} players',
                              style: const TextStyle(fontFamily: 'Poppins',
                                  fontSize: 10, color: AppColors.darkTextHint)),
                        ]),
                      ]),
                    )),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Manage (active/suspended only) ─────────────────────────
                if (!isPending)
                  _ManageActionsCard(arena: arena, ctrl: ctrl),
              ]),
            ),
          ),
        ],
      ),
    );
  }

}

// ── Sticky approval bar (pending only) ──────────────────────────────────────

class _ApprovalBar extends StatelessWidget {
  const _ApprovalBar({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: AppColors.darkCard,
        border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: Row(children: [
        // Reject
        Expanded(
          child: GestureDetector(
            onTap: () => _showRejectDialog(context),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.4)),
              ),
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel_rounded,
                        color: AppColors.error, size: 18),
                    SizedBox(width: 6),
                    Text('Reject',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: AppColors.error)),
                  ]),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Approve
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: () {
              ctrl.approveArena(arena.id);
              Get.back();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [kAdminAccent, kAdminAccentLight]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text('Approve Arena',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ]),
            ),
          ),
        ),
      ]),
    );
  }

  void _showRejectDialog(BuildContext context) {
    final reasonCtrl = TextEditingController();
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Reject Arena',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Reason (shown to owner):',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 13, color: AppColors.darkTextSecondary)),
        const SizedBox(height: 10),
        TextField(
          controller: reasonCtrl,
          maxLines: 3,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. Missing photos, incomplete address...',
            hintStyle: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, color: AppColors.darkTextHint),
            filled: true, fillColor: AppColors.darkBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.darkBorder)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.darkBorder)),
          ),
        ),
      ]),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.rejectArena(arena.id, reasonCtrl.text),
          child: const Text('Reject',
              style: TextStyle(color: AppColors.error,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }
}

// ── Manage card (active / suspended) ────────────────────────────────────────

class _ManageActionsCard extends StatelessWidget {
  const _ManageActionsCard({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    final isActive = arena.status == 'active';
    return GestureDetector(
      onTap: () => isActive
          ? _showSuspendDialog(context)
          : _showReactivateDialog(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.error.withValues(alpha: 0.08)
              : kAdminAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isActive
                  ? AppColors.error.withValues(alpha: 0.3)
                  : kAdminAccent.withValues(alpha: 0.4)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(
            isActive ? Icons.block_rounded : Icons.play_circle_rounded,
            color: isActive ? AppColors.error : kAdminAccentLight,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            isActive ? 'Suspend Arena' : 'Reactivate Arena',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 14, fontWeight: FontWeight.w700,
                color: isActive ? AppColors.error : kAdminAccentLight),
          ),
        ]),
      ),
    );
  }

  void _showSuspendDialog(BuildContext context) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Suspend Arena?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text(
          '"${arena.name}" will go offline. Customers won\'t be able to book it.',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.suspendArena(arena.id),
          child: const Text('Suspend',
              style: TextStyle(color: AppColors.error,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }

  void _showReactivateDialog(BuildContext context) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Reactivate Arena?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text('"${arena.name}" will go live and be bookable again.',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () => ctrl.reactivateArena(arena.id),
          child: const Text('Reactivate',
              style: TextStyle(color: AppColors.primary,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }
}

// ── Status badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'active'    => ('● Active',    AppColors.primary),
      'pending'   => ('⏳ Pending Review', AppColors.warning),
      'suspended' => ('✕ Suspended', AppColors.error),
      _           => ('Unknown',     AppColors.darkTextHint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 11, fontWeight: FontWeight.w700,
              color: color)),
    );
  }
}

// ── Booking stat chip ────────────────────────────────────────────────────────

class _BookingStatChip extends StatelessWidget {
  const _BookingStatChip(
      {required this.label, required this.count, required this.color});
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(children: [
          Text('$count',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 16, fontWeight: FontWeight.w800,
                  color: color)),
          Text(label,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 9, color: AppColors.darkTextHint)),
        ]),
      ),
    );
  }
}

// ── Shared section card ───────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.titleIcon,
  });
  final String title;
  final List<Widget> children;
  final IconData? titleIcon;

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
        Row(children: [
          if (titleIcon != null) ...[
            Icon(titleIcon, color: kAdminAccentLight, size: 15),
            const SizedBox(width: 6),
          ],
          Text(title,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary)),
        ]),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

// ── Info row ─────────────────────────────────────────────────────────────────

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
          width: 120,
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
