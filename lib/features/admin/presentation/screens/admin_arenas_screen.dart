import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/widgets/arena_image.dart';

class AdminArenasScreen extends StatelessWidget {
  const AdminArenasScreen({super.key});

  static const _filters = [
    ('all',       'All'),
    ('pending',   'Pending'),
    ('active',    'Active'),
    ('suspended', 'Suspended'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('Arenas',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Obx(() {
            final current = ctrl.arenaStatusFilter.value;
            return SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _filters.map((f) {
                  final (value, label) = f;
                  final sel = current == value;
                  final isPending = value == 'pending';
                  final pendingCt = ctrl.pendingArenaCount;
                  return GestureDetector(
                    onTap: () => ctrl.arenaStatusFilter.value = value,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? kAdminAccent.withValues(alpha: 0.15)
                            : AppColors.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? kAdminAccentLight : AppColors.darkBorder,
                        ),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(label,
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: sel
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: sel
                                    ? kAdminAccentLight
                                    : AppColors.darkTextSecondary)),
                        if (isPending && pendingCt > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('$pendingCt',
                                style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 9, fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ],
                      ]),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ),
      ),
      body: Obx(() {
        final list = ctrl.filteredArenas;
        if (list.isEmpty) {
          return const Center(
            child: Text('No arenas found',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 14, color: AppColors.darkTextHint)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: list.length,
          itemBuilder: (_, i) => _ArenaTile(arena: list[i], ctrl: ctrl),
        );
      }),
    );
  }
}

class _ArenaTile extends StatelessWidget {
  const _ArenaTile({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) {
    final isPending   = arena.status == 'pending';
    final isSuspended = arena.status == 'suspended';
    final (statusLabel, statusColor) = switch (arena.status) {
      'active'    => ('Active',    AppColors.primary),
      'pending'   => ('Pending',   AppColors.warning),
      'suspended' => ('Suspended', AppColors.error),
      _           => ('Unknown',   AppColors.darkTextHint),
    };

    return GestureDetector(
      onTap: () => ctrl.goToArenaDetail(arena),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPending
                ? AppColors.warning.withValues(alpha: 0.4)
                : isSuspended
                    ? AppColors.error.withValues(alpha: 0.3)
                    : AppColors.darkBorder,
            width: isPending ? 1.5 : 0.5,
          ),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              // Thumbnail (falls back to sport icon)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ArenaImage(
                  arena: arena,
                  height: 46,
                  width: 46,
                  iconSize: 22,
                  iconOpacity: 0.4,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(arena.name,
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(statusLabel,
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 10, fontWeight: FontWeight.w700,
                            color: statusColor)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('${arena.area}, ${arena.city}  •  ${arena.courts.length} court(s)  •  ${arena.sport}',
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, color: AppColors.darkTextHint)),
                Text('Owner: ${arena.ownerName}',
                    style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, color: AppColors.darkTextSecondary)),
              ])),
            ]),
          ),

          // Pending — show review CTA (approve is inside the detail screen)
          if (isPending) ...[
            const Divider(height: 1, color: AppColors.darkBorder),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(children: [
                const Icon(Icons.pending_actions_rounded,
                    color: AppColors.warning, size: 14),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('Needs review before approval',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 11, color: AppColors.warning)),
                ),
                GestureDetector(
                  onTap: () => ctrl.goToArenaDetail(arena),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [kAdminAccent, kAdminAccentLight]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.visibility_rounded,
                          color: Colors.white, size: 13),
                      SizedBox(width: 5),
                      Text('Review',
                          style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 11, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

}
