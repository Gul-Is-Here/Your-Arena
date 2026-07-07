import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/featured_request_model.dart';
import 'package:your_arena/shared/models/user_model.dart';

const _kGold  = Color(0xFFF59E0B);
const _kGoldL = Color(0xFFFBBF24);

class AdminFeaturedDetailScreen extends StatelessWidget {
  const AdminFeaturedDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final request = Get.arguments as FeaturedRequestModel;
    final ctrl    = Get.find<AdminController>();

    // Lookup real arena + owner from already-loaded lists
    final ArenaModel? arena =
        ctrl.arenas.firstWhereOrNull((a) => a.id == request.arenaId);
    final UserModel? owner =
        ctrl.owners.firstWhereOrNull((o) => o.uid == request.ownerId);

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
          request:      request,
          arena:        arena,
          owner:        owner,
          headerColors: headerColors,
          isPending:    isPending,
          isActive:     isActive,
          isRejected:   isRejected,
        ),

        // ── Scrollable body ───────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Arena info
                _SectionCard(
                  icon:      Icons.stadium_rounded,
                  iconColor: const Color(0xFF8B5CF6),
                  title:     'Arena Details',
                  child: arena == null
                      ? Text('Arena: ${request.arenaName}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextSecondary))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow('Name',     arena.name),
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

                // Plan details
                _SectionCard(
                  icon:      Icons.workspace_premium_rounded,
                  iconColor: _kGold,
                  title:     'Featured Plan',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow('Duration',  '${request.durationDays} days'),
                      _InfoRow('Amount',    CurrencyFormatter.format(request.amount)),
                      _InfoRow('Per Day',
                          CurrencyFormatter.format(request.amount / request.durationDays)),
                      _InfoRow('Requested', _formatDate(request.requestedAt)),
                      if (request.startDate != null)
                        _InfoRow('Started', _formatDate(request.startDate!)),
                      if (request.endDate != null)
                        _InfoRow('Expires', _formatDate(request.endDate!)),
                      if (isRejected && request.rejectionReason != null)
                        _InfoRow('Rejection Reason', request.rejectionReason!,
                            valueColor: AppColors.error),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Owner info
                _SectionCard(
                  icon:      Icons.business_center_rounded,
                  iconColor: AppColors.info,
                  title:     'Owner Details',
                  child: owner == null
                      ? Text('Owner ID: ${request.ownerId}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.darkTextSecondary))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow('Name',   owner.name),
                            _InfoRow('Phone',  owner.phone),
                            _InfoRow('Email',  owner.email),
                            _InfoRow('City',   owner.city),
                            _InfoRow('Joined', _formatDate(owner.createdAt)),
                          ],
                        ),
                ),

                const SizedBox(height: 14),

                // Payment section
                _PaymentSection(request: request),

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
  final FeaturedRequestModel request;
  final ArenaModel?          arena;
  final UserModel?           owner;
  final List<Color>          headerColors;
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
              const Text(
                'Featured Request',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
              Text(
                request.arenaName,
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
  final Color  color;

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
  final String   label;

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
  final Color    iconColor;
  final String   title;
  final Widget   child;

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
  final String  label, value;
  final Color?  valueColor;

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

// ── Payment Section ───────────────────────────────────────────────────────────

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({required this.request});
  final FeaturedRequestModel request;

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
            const Text('Payment',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary)),
          ]),
          const SizedBox(height: 14),
          const Divider(color: AppColors.darkBorder, height: 1),
          const SizedBox(height: 14),

          if (request.paymentScreenshotUrl != null) ...[
            // Show actual uploaded screenshot
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                request.paymentScreenshotUrl!,
                width: double.infinity,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(color: _kGold),
                        )),
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Screenshot could not be loaded',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.darkTextHint)),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(children: [
                Icon(Icons.info_outline_rounded,
                    color: AppColors.darkTextHint.withValues(alpha: 0.5),
                    size: 18),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'No payment screenshot uploaded yet. '
                    'Verify payment manually via JazzCash history before approving.',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.darkTextHint,
                        height: 1.5),
                  ),
                ),
              ]),
            ),
          ],

          _InfoRow('Amount',    CurrencyFormatter.format(request.amount)),
          _InfoRow('Requested', _formatDate(request.requestedAt)),
          _InfoRow('Plan',      '${request.durationDays} days'),
        ]),
      );
}

// ── Active Notice ─────────────────────────────────────────────────────────────

class _ActiveNotice extends StatelessWidget {
  const _ActiveNotice({required this.request});
  final FeaturedRequestModel request;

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
                : "This arena's featured promotion has expired.",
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
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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

class _ActionBar extends StatefulWidget {
  const _ActionBar({required this.request, required this.ctrl});
  final FeaturedRequestModel request;
  final AdminController      ctrl;

  @override
  State<_ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends State<_ActionBar> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: const BoxDecoration(
            color: AppColors.darkCard,
            border: Border(top: BorderSide(color: AppColors.darkBorder)),
          ),
          child: Row(children: [
            // Reject button
            Expanded(
              child: GestureDetector(
                onTap: _isLoading ? null : () => _showRejectDialog(context),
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
                onTap: _isLoading ? null : () => _showApproveDialog(context),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: _isLoading
                        ? null
                        : const LinearGradient(
                            colors: [_kGold, _kGoldL],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight),
                    color: _isLoading ? AppColors.darkBorder : null,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _isLoading
                      ? const Center(
                          child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: _kGold, strokeWidth: 2)))
                      : const Row(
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Approve Featured?',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        content: Text(
          'This will activate the ${widget.request.durationDays}-day featured '
          'promotion for PKR ${widget.request.amount.toStringAsFixed(0)}. '
          'The arena will appear as "Featured" across the app immediately.',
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
            onTap: () async {
              Navigator.of(context).pop();
              setState(() => _isLoading = true);
              await widget.ctrl
                  .approveFeaturedRequest(widget.request.id);
              if (mounted) setState(() => _isLoading = false);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                borderSide:
                    const BorderSide(color: AppColors.darkBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.darkBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.error),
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
            onTap: () async {
              Navigator.of(context).pop();
              setState(() => _isLoading = true);
              await widget.ctrl.rejectFeaturedRequest(
                  widget.request.id, reasonCtrl.text);
              if (mounted) setState(() => _isLoading = false);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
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

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
