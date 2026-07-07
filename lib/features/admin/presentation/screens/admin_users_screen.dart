import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/models/user_model.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Users',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Obx(() {
            final tab = ctrl.userTab.value;
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(children: [
                _TabBtn(label: 'Owners',    index: 0, current: tab,
                    onTap: () => ctrl.userTab.value = 0),
                _TabBtn(label: 'Customers', index: 1, current: tab,
                    onTap: () => ctrl.userTab.value = 1),
              ]),
            );
          }),
        ),
      ),
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: kAdminAccent),
          );
        }
        final tab = ctrl.userTab.value;
        return tab == 0
            ? _OwnersList(ctrl: ctrl)
            : _CustomersList(ctrl: ctrl);
      }),
    );
  }
}

class _TabBtn extends StatelessWidget {
  const _TabBtn({
    required this.label, required this.index,
    required this.current, required this.onTap,
  });
  final String label;
  final int index, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sel = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: sel ? kAdminAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : AppColors.darkTextSecondary)),
        ),
      ),
    );
  }
}

// ── Owners list ──────────────────────────────────────────────────────────────

class _OwnersList extends StatelessWidget {
  const _OwnersList({required this.ctrl});
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = ctrl.filteredOwners;
      if (list.isEmpty) {
        return const Center(child: Text('No owners found',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 14, color: AppColors.darkTextHint)));
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: list.length,
        itemBuilder: (_, i) => _OwnerTile(owner: list[i], ctrl: ctrl),
      );
    });
  }
}

class _OwnerTile extends StatelessWidget {
  const _OwnerTile({required this.owner, required this.ctrl});
  final UserModel owner;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    // Count arenas that belong to this owner from the real Firestore list
    final arenaCount = ctrl.arenas
        .where((a) => a.ownerId == owner.uid)
        .length;
    final isSuspended = owner.status == 'suspended';

    return GestureDetector(
      onTap: () => ctrl.goToOwnerDetail(owner),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSuspended
                ? AppColors.error.withValues(alpha: 0.3)
                : AppColors.darkBorder,
            width: 0.5,
          ),
        ),
        child: Row(children: [
          // Avatar
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isSuspended
                    ? [AppColors.error.withValues(alpha: 0.4),
                       AppColors.error.withValues(alpha: 0.2)]
                    : [kAdminAccent.withValues(alpha: 0.6),
                       kAdminAccentLight.withValues(alpha: 0.4)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(owner.initials,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: Colors.white))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(owner.name,
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary)),
              ),
              if (isSuspended)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Suspended',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 9, fontWeight: FontWeight.w700,
                          color: AppColors.error)),
                ),
            ]),
            const SizedBox(height: 3),
            Text('${owner.phone}  •  ${owner.city}',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextHint)),
            Text('$arenaCount arena(s)  •  Joined ${_fmt(owner.createdAt)}',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.darkTextSecondary)),
          ])),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.darkTextHint, size: 20),
        ]),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year.toString().substring(2)}';
}

// ── Customers list ───────────────────────────────────────────────────────────

class _CustomersList extends StatelessWidget {
  const _CustomersList({required this.ctrl});
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = ctrl.filteredCustomers;
      if (list.isEmpty) {
        return const Center(child: Text('No customers found',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 14, color: AppColors.darkTextHint)));
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: list.length,
        itemBuilder: (_, i) => _CustomerTile(
            customer: list[i], ctrl: ctrl),
      );
    });
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer, required this.ctrl});
  final UserModel customer;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    final isSuspended = customer.status == 'suspended';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSuspended
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.darkBorder,
          width: 0.5,
        ),
      ),
      child: Row(children: [
        // Avatar
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: isSuspended
                ? AppColors.error.withValues(alpha: 0.15)
                : AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(customer.initials,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: isSuspended
                      ? AppColors.error
                      : AppColors.primary))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(customer.name,
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppColors.darkTextPrimary)),
            ),
            if (isSuspended)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Suspended',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 9, fontWeight: FontWeight.w700,
                        color: AppColors.error)),
              ),
          ]),
          const SizedBox(height: 3),
          Text('${customer.phone}  •  ${customer.city}',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
          Text('Joined ${_fmt(customer.createdAt)}',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextSecondary)),
        ])),
        // Inline suspend / reactivate
        GestureDetector(
          onTap: () => isSuspended
              ? ctrl.reactivateCustomer(customer.uid)
              : _showSuspendDialog(context, customer),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSuspended
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: isSuspended
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : AppColors.error.withValues(alpha: 0.3)),
            ),
            child: Text(isSuspended ? 'Restore' : 'Suspend',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: isSuspended ? AppColors.primary : AppColors.error)),
          ),
        ),
      ]),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year.toString().substring(2)}';

  void _showSuspendDialog(BuildContext context, UserModel customer) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Suspend Customer?',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary)),
      content: Text('${customer.name} will lose access to the platform.',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.darkTextSecondary)),
      actions: [
        TextButton(onPressed: Get.back,
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.darkTextHint))),
        TextButton(
          onPressed: () {
            ctrl.suspendCustomer(customer.uid);
            Get.back();
          },
          child: const Text('Suspend',
              style: TextStyle(color: AppColors.error,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }
}
