import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

const _kGold  = Color(0xFFF59E0B);
const _kGoldL = Color(0xFFFBBF24);

class AdminFeaturedDetailScreen extends StatelessWidget {
  const AdminFeaturedDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final request = Get.arguments as MockFeaturedRequest;
    final ctrl    = Get.find<AdminController>();

    final arena = mockArenas.firstWhereOrNull((a) => a.id == request.arenaId);
    final owner = mockOwners.firstWhereOrNull((o) => o.id == request.ownerId);

    final isPending  = request.status == 'payment_submitted';
    final isActive   = request.status == 'active';
    final isRejected = request.status == 'rejected';

    final headerColors = isPending
        ? [_kGold, _kGoldL]
        : isActive
            ? [const Color(0xFF10B981), const Color(0xFF34D399)]
            : isRejected
                ? [AppColors.error, const Color(0xFFFC8181)]
                : [AppColors.darkTextHint, AppColors.darkTextSecondary];

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Column(children: [
        // ── Gradient header ───────────────────────────────────────────────
        _GradientHeader(
          request: request,
          arena: arena,
          owner: owner,
          headerColors: headerColors,
          isPending: isPending,
          isActive: isActive,
          isRejected: isRejected,
        ),

        // ── Scrollable body ───────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Arena info card
                _SectionCard(
                  icon: Icons.stadium_rounded,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'Arena Details',
                  child: arena == null
                      ? Text('Arena ID: ${request.arenaId}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextSecondary))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow('Name', arena.name),
                            _InfoRow('Location', '${arena.area}, ${arena.city}'),
                            _InfoRow('Rating',
                                '${arena.rating} ★ (${arena.reviewCount} reviews)'),
                            _InfoRow('Status', arena.status.toUpperCase(),
                                valueColor: arena.status == 'active'
                                    ? AppColors.primary
                                    : AppColors.warning),
                          ],
                        ),
                ),

                const SizedBox(height: 14),

                // Plan details card
                _SectionCard(
                  icon: Icons.workspace_premium_rounded,
                  iconColor: _kGold,
                  title: 'Featured Plan',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow('Duration', '${request.durationDays} days'),
                      _InfoRow('Amount', CurrencyFormatter.format(request.amount)),
                      _InfoRow('Per Day',
                          CurrencyFormatter.format(
                              request.amount / request.durationDays)),
                      _InfoRow('Requested',
                          _formatDate(request.requestedAt)),
                      if (request.startDate != null)
                        _InfoRow('Started', _formatDate(request.startDate!)),
                      if (request.endDate != null)
                        _InfoRow('Expires', _formatDate(request.endDate!)),
                      if (isRejected && request.rejectionReason != null)
                        _InfoRow('Rejection Reason',
                            request.rejectionReason!,
                            valueColor: AppColors.error),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Owner info card
                _SectionCard(
                  icon: Icons.business_center_rounded,
                  iconColor: AppColors.info,
                  title: 'Owner Details',
                  child: owner == null
                      ? Text('Owner ID: ${request.ownerId}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextSecondary))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow('Name', owner.name),
                            _InfoRow('Phone', owner.phone),
                            _InfoRow('City', owner.city),
                            _InfoRow('Joined', _formatDate(owner.joinedAt)),
                          ],
                        ),
                ),

                const SizedBox(height: 14),

                // Mock payment screenshot section
                _PaymentScreenshotSection(request: request, arena: arena),

                if (isActive) ...[
                  const SizedBox(height: 14),
                  _ActiveNotice(request: request),
                ],

                if (isRejected) ...[
                  const SizedBox(height: 14),
                  _RejectedNotice(reason: request.rejectionReason),
                ],
              ],
            ),
          ),
        ),
      ]),

      // ── Action bar for pending requests ──────────────────────────────────
      bottomNavigationBar: isPending
          ? _ActionBar(request: request, ctrl: ctrl)
          : null,
    );
  }
}

// ── Gradient Header ───────────────────────────────────────────────────────────

class _GradientHeader extends StatelessWidget {
  const _GradientHeader({
    required this.request,
    required this.arena,
    required this.owner,
    required this.headerColors,
    required this.isPending,
    required this.isActive,
    required this.isRejected,
  });
  final MockFeaturedRequest request;
  final MockArena? arena;
  final MockOwner? owner;
  final List<Color> headerColors;
  final bool isPending, isActive, isRejected;

  @override
  Widget build(BuildContext context) {
    final statusLabel = isPending
        ? 'Pending Review'
        : isActive
            ? 'Active'
            : isRejected
                ? 'Rejected'
                : 'Expired';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            headerColors[0].withValues(alpha: 0.85),
            headerColors[1].withValues(alpha: 0.4),
            AppColors.darkBg,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back + badge
              Row(children: [
                GestureDetector(
                  onTap: Get.back,
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),
                const Spacer(),
                _HeaderBadge(label: statusLabel, color: headerColors[0]),
              ]),
              const SizedBox(height: 16),
              // Star icon
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.workspace_premium_rounded,
                    color: headerColors[0], size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                'Featured Request',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
              Text(
                arena?.name ?? 'Arena',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: 10),
              Row(children: [
                _HeaderChip(
                    icon: Icons.schedule_rounded,
                    label: '${request.durationDays}d plan'),
                const SizedBox(width: 8),
                _HeaderChip(
                    icon: Icons.payments_rounded,
                    label: CurrencyFormatter.format(request.amount)),
                const SizedBox(width: 8),
                _HeaderChip(
                    icon: Icons.person_rounded,
                    label: owner?.name ?? request.ownerId),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color)),
      );
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.white60, size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Colors.white70)),
        ]),
      );
}

// ── Section Card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.darkBorder, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 10),
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary)),
          ]),
          const SizedBox(height: 14),
          const Divider(color: AppColors.darkBorder, height: 1),
          const SizedBox(height: 14),
          child,
        ]),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.valueColor});
  final String label, value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.darkTextHint)),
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

// ── Mock Payment Screenshot ───────────────────────────────────────────────────

class _PaymentScreenshotSection extends StatelessWidget {
  const _PaymentScreenshotSection({
    required this.request,
    required this.arena,
  });
  final MockFeaturedRequest request;
  final MockArena? arena;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: request.status == 'payment_submitted'
                ? _kGold.withValues(alpha: 0.3)
                : AppColors.darkBorder,
            width: 0.5,
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B7F).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.receipt_rounded,
                  color: Color(0xFFFF3B7F), size: 17),
            ),
            const SizedBox(width: 10),
            const Text('Payment Screenshot',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _kGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('MOCK',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _kGold)),
            ),
          ]),
          const SizedBox(height: 14),
          const Divider(color: AppColors.darkBorder, height: 1),
          const SizedBox(height: 16),

          // Mock JazzCash screenshot
          _MockJazzCashReceipt(request: request, arena: arena),

          const SizedBox(height: 12),
          const Text(
            '⚠ In production, the owner\'s actual payment screenshot will appear here. Verify that the transaction amount, number, and reference match before approving.',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.darkTextHint,
                height: 1.5),
          ),
        ]),
      );
}

class _MockJazzCashReceipt extends StatelessWidget {
  const _MockJazzCashReceipt({
    required this.request,
    required this.arena,
  });
  final MockFeaturedRequest request;
  final MockArena? arena;

  @override
  Widget build(BuildContext context) {
    // Simulate a JazzCash phone screenshot
    final txId = 'JC${request.id.hashCode.abs() % 9000000 + 1000000}';
    final dateStr = _formatDate(request.requestedAt);
    final owner = mockOwners.firstWhereOrNull((o) => o.id == request.ownerId);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A0A2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2D1B55), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: [
        // JazzCash header bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF2D55), Color(0xFFFF6B35)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
          ),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('J',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(width: 10),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('JazzCash',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              Text('Mobile Account',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: Colors.white70)),
            ]),
            const Spacer(),
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 22),
          ]),
        ),

        // Transaction success banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            color: Color(0xFF0D1F1A),
          ),
          child: Column(children: [
            Container(
              width: 52, height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(height: 8),
            const Text('Transaction Successful',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ]),
        ),

        // Amount
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          color: const Color(0xFF100820),
          child: Column(children: [
            const Text('Amount Sent',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Colors.white54)),
            const SizedBox(height: 4),
            Text(
              'PKR ${request.amount.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white),
            ),
          ]),
        ),

        // Details rows
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF0D0A1A),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(17)),
          ),
          child: Column(children: [
            _ReceiptRow('From', owner?.phone ?? '03XX-XXXXXXX'),
            const Divider(color: Color(0xFF2D1B55), height: 20),
            _ReceiptRow('To', '03001234567'),
            _ReceiptRow('Name', 'Your Arena Pvt Ltd'),
            const Divider(color: Color(0xFF2D1B55), height: 20),
            _ReceiptRow('Reference', arena?.name ?? 'Arena Featured'),
            _ReceiptRow('Transaction ID', txId),
            _ReceiptRow('Date & Time', '$dateStr · ${_formatTime(request.requestedAt)}'),
          ]),
        ),
      ]),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Colors.white38)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70)),
          ),
        ]),
      );
}

// ── Active Notice ─────────────────────────────────────────────────────────────

class _ActiveNotice extends StatelessWidget {
  const _ActiveNotice({required this.request});
  final MockFeaturedRequest request;

  @override
  Widget build(BuildContext context) {
    final daysLeft = request.endDate != null
        ? request.endDate!.difference(DateTime.now()).inDays
        : 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.verified_rounded, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            daysLeft > 0
                ? 'This arena is currently featured. Expires in $daysLeft day${daysLeft != 1 ? 's' : ''}.'
                : 'This arena\'s featured promotion has expired.',
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary),
          ),
        ),
      ]),
    );
  }
}

// ── Rejected Notice ───────────────────────────────────────────────────────────

class _RejectedNotice extends StatelessWidget {
  const _RejectedNotice({required this.reason});
  final String? reason;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.cancel_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('This request was rejected.',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error)),
              if (reason != null) ...[
                const SizedBox(height: 4),
                Text(reason!,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.error)),
              ],
            ]),
          ),
        ]),
      );
}

// ── Action Bar ────────────────────────────────────────────────────────────────

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.request, required this.ctrl});
  final MockFeaturedRequest request;
  final AdminController ctrl;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            border: Border(
              top: BorderSide(color: AppColors.darkBorder),
            ),
          ),
          child: Row(children: [
            // Reject button
            Expanded(
              child: GestureDetector(
                onTap: () => _showRejectDialog(context),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.close_rounded,
                          color: AppColors.error, size: 18),
                      SizedBox(width: 6),
                      Text('Reject',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.error)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Approve button
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () => _showApproveDialog(context),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kGold, _kGoldL],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.workspace_premium_rounded,
                          color: Colors.black, size: 18),
                      SizedBox(width: 8),
                      Text('Approve Featured',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.black)),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ),
      );

  void _showApproveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Approve Featured?',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        content: Text(
          'This will activate the ${request.durationDays}-day featured promotion '
          'for PKR ${request.amount.toStringAsFixed(0)}. The arena will appear '
          'as "Featured" across the app immediately.',
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextSecondary,
              height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.darkTextHint)),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              ctrl.approveFeaturedRequest(request.id);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [_kGold, _kGoldL]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('Approve',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.black)),
            ),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Reject Request',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
            'Provide a reason for rejection. The owner will be notified.',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.darkTextSecondary,
                height: 1.5),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: reasonCtrl,
            maxLines: 3,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.darkTextPrimary),
            decoration: InputDecoration(
              hintText: 'e.g. Payment screenshot unclear...',
              hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.darkTextHint),
              filled: true,
              fillColor: AppColors.darkBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.error),
              ),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.darkTextHint)),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              ctrl.rejectFeaturedRequest(request.id, reasonCtrl.text);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.5)),
              ),
              child: const Text('Reject',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _formatDate(DateTime dt) =>
    '${dt.day} ${_months[dt.month - 1]} ${dt.year}';

String _formatTime(DateTime dt) {
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final m = dt.minute.toString().padLeft(2, '0');
  final ampm = dt.hour < 12 ? 'AM' : 'PM';
  return '$h:$m $ampm';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
