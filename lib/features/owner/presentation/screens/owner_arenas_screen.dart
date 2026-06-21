import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';

class OwnerArenasScreen extends StatelessWidget {
  const OwnerArenasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        title: const Text('My Arenas'),
        actions: [
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.arenaSetup),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text('Add Arena',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: Colors.white)),
              ]),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final arenas = ctrl.ownArenas;
        if (arenas.isEmpty) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.stadium_rounded,
                  size: 64, color: AppColors.darkTextHint.withValues(alpha: 0.3)),
              const SizedBox(height: 16),
              const Text('No arenas yet',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 16, color: AppColors.darkTextHint)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.arenaSetup),
                child: const Text('Register your first arena →',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 14, color: AppColors.accent,
                      fontWeight: FontWeight.w600)),
              ),
            ]),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: arenas.length,
          itemBuilder: (_, i) => _ArenaCard(
            arena: arenas[i],
            ctrl: ctrl,
          ),
        );
      }),
    );
  }
}

class _ArenaCard extends StatelessWidget {
  const _ArenaCard({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final OwnerController ctrl;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.viewArena, arguments: arena),
    child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: arena.status == 'pending'
              ? AppColors.warning.withValues(alpha: 0.5)
              : AppColors.darkBorder,
          width: arena.status == 'pending' ? 1 : 0.5,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Hero placeholder
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.darkCardAlt,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Stack(
            children: [
              Center(child: Icon(sportIcon(arena.sport),
                  size: 52,
                  color: AppColors.accent.withValues(alpha: 0.2))),
              // Status badge
              Positioned(
                top: 10, right: 10,
                child: _StatusBadge(status: arena.status),
              ),
              if (arena.isVerified)
                Positioned(
                  top: 10, left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4)),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.verified_rounded,
                          color: AppColors.primary, size: 10),
                      SizedBox(width: 3),
                      Text('Verified', style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 9, fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                    ]),
                  ),
                ),
            ],
          ),
        ),

        // Details
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(arena.name,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.location_on_rounded,
                  size: 13, color: AppColors.darkTextHint),
              const SizedBox(width: 4),
              Text('${arena.area}, ${arena.city}',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.darkTextHint)),
            ]),
            const SizedBox(height: 12),

            // Stats row
            Row(children: [
              _StatChip(
                icon: Icons.sports_rounded,
                label: '${arena.courts.length} Courts',
                color: AppColors.accent,
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.star_rounded,
                label: arena.rating > 0
                    ? arena.rating.toStringAsFixed(1)
                    : 'New',
                color: const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.payments_rounded,
                label: arena.priceRangeLabel,
                color: AppColors.primary,
              ),
            ]),

            if (arena.status == 'pending') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: const Row(children: [
                  Icon(Icons.hourglass_top_rounded,
                      color: AppColors.warning, size: 14),
                  SizedBox(width: 8),
                  Expanded(child: Text(
                    'Awaiting admin approval. Usually within 24 hours.',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 11, color: AppColors.warning),
                  )),
                ]),
              ),
            ],
          ]),
        ),
      ]),
    ),
  );
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon, required this.label, required this.color,
  });
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: color),
      const SizedBox(width: 4),
      Text(label,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
            fontWeight: FontWeight.w600, color: color)),
    ]),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'active'    => ('Active',    AppColors.primary),
      'pending'   => ('Pending',   AppColors.warning),
      'suspended' => ('Suspended', AppColors.error),
      _           => ('Unknown',   AppColors.darkTextHint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
            fontWeight: FontWeight.w700, color: color)),
    );
  }
}
