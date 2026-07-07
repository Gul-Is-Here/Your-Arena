import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/shared/models/featured_request_model.dart';

const _kGold  = Color(0xFFF59E0B);
const _kGoldL = Color(0xFFFBBF24);

class AdminFeaturedRequestsScreen extends StatelessWidget {
  const AdminFeaturedRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        leading: GestureDetector(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.darkTextPrimary, size: 20),
        ),
        title: const Text(
          'Featured Requests',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary),
        ),
        actions: [
          Obx(() {
            final count = ctrl.pendingFeaturedCount;
            if (count == 0) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(right: 16),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _kGold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _kGold.withValues(alpha: 0.4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.hourglass_top_rounded,
                    color: _kGold, size: 12),
                const SizedBox(width: 4),
                Text('$count pending',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _kGold)),
              ]),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          // ── Filter tabs ─────────────────────────────────────────────────
          Obx(() {
            final current = ctrl.featuredStatusFilter.value;
            return _FilterTabs(ctrl: ctrl, currentFilter: current);
          }),
          const SizedBox(height: 8),
          // ── List ────────────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(color: _kGold));
              }
              final list = ctrl.filteredFeaturedRequests;
              if (list.isEmpty) {
                return _EmptyState(filter: ctrl.featuredStatusFilter.value);
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: list.length,
                itemBuilder: (_, i) => _FeaturedRequestTile(
                  request: list[i],
                  ctrl: ctrl,
                  onReview: () => ctrl.goToFeaturedDetail(list[i]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Filter Tabs ───────────────────────────────────────────────────────────────

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.ctrl, required this.currentFilter});
  final AdminController ctrl;
  final String currentFilter;

  static const _tabs = [
    ('all',      'All'),
    ('pending',  'Pending'),
    ('active',   'Active'),
    ('rejected', 'Rejected'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (key, label) = _tabs[i];
          final active = currentFilter == key;
          final Color accent = key == 'pending'
              ? _kGold
              : key == 'active'
                  ? AppColors.primary
                  : key == 'rejected'
                      ? AppColors.error
                      : const Color(0xFF8B5CF6);
          return GestureDetector(
            onTap: () => ctrl.featuredStatusFilter.value = key,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: active
                    ? accent.withValues(alpha: 0.15)
                    : AppColors.darkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active
                      ? accent.withValues(alpha: 0.5)
                      : AppColors.darkBorder,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? accent : AppColors.darkTextHint),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Request Tile ──────────────────────────────────────────────────────────────

class _FeaturedRequestTile extends StatelessWidget {
  const _FeaturedRequestTile({
    required this.request,
    required this.ctrl,
    required this.onReview,
  });
  final FeaturedRequestModel request;
  final AdminController      ctrl;
  final VoidCallback         onReview;

  @override
  Widget build(BuildContext context) {
    // Look up owner name from already-loaded owners list
    final ownerName = ctrl.owners
            .firstWhereOrNull((o) => o.uid == request.ownerId)
            ?.name ??
        'Owner';

    final (statusLabel, statusColor) = _statusStyle(request.status);

    return GestureDetector(
      onTap: onReview,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: request.status == 'payment_submitted'
                ? _kGold.withValues(alpha: 0.4)
                : AppColors.darkBorder,
            width: request.status == 'payment_submitted' ? 1.5 : 0.5,
          ),
        ),
        child: Row(children: [
          // Icon
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  statusColor.withValues(alpha: 0.3),
                  statusColor.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.workspace_premium_rounded,
                color: statusColor, size: 22),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.arenaName,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkTextPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '$ownerName  ·  ${request.durationDays}d plan  ·  ${CurrencyFormatter.format(request.amount)}',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.darkTextHint),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  _StatusBadge(label: statusLabel, color: statusColor),
                  const SizedBox(width: 8),
                  Text(
                    _dateLabel(request),
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: AppColors.darkTextHint),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // CTA
          if (request.status == 'payment_submitted')
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [_kGold, _kGoldL],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Review',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.black),
              ),
            )
          else
            Icon(Icons.chevron_right_rounded,
                color: AppColors.darkTextHint, size: 20),
        ]),
      ),
    );
  }

  static (String, Color) _statusStyle(String status) => switch (status) {
        'payment_submitted' => ('Pending Review', _kGold),
        'active'            => ('Active',         AppColors.primary),
        'rejected'          => ('Rejected',       AppColors.error),
        'expired'           => ('Expired',        AppColors.darkTextHint),
        _                   => ('Pending Payment', AppColors.darkTextHint),
      };

  String _dateLabel(FeaturedRequestModel r) {
    if (r.status == 'active' && r.endDate != null) {
      final days = r.endDate!.difference(DateTime.now()).inDays;
      return days > 0 ? 'Expires in ${days}d' : 'Expired';
    }
    final ago = DateTime.now().difference(r.requestedAt).inDays;
    return ago == 0 ? 'Requested today' : 'Requested ${ago}d ago';
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});
  final String label;
  final Color  color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color),
        ),
      );
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});
  final String filter;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.workspace_premium_rounded,
              size: 56,
              color: AppColors.darkTextHint.withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(
            filter == 'pending'
                ? 'No pending reviews'
                : 'No featured requests',
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextSecondary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Featured requests from arena owners\nwill appear here',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.darkTextHint),
          ),
        ]),
      );
}
