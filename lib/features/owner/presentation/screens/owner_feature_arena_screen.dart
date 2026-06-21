import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';
import 'package:your_arena/shared/models/arena_model.dart';

// ── Feature plans ─────────────────────────────────────────────────────────────

class _Plan {
  const _Plan({
    required this.days,
    required this.price,
    required this.label,
    this.tag = '',
  });
  final int    days;
  final double price;
  final String label;
  final String tag; // e.g. 'BEST VALUE'
}

const _plans = [
  _Plan(days: 3,  price: 1000, label: 'Starter'),
  _Plan(days: 5,  price: 1500, label: 'Standard'),
  _Plan(days: 7,  price: 1800, label: 'Popular',  tag: 'BEST VALUE'),
  _Plan(days: 10, price: 2500, label: 'Extended'),
  _Plan(days: 15, price: 3500, label: 'Pro'),
  _Plan(days: 30, price: 7000, label: 'Premium',  tag: 'MAX REACH'),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class OwnerFeatureArenaScreen extends StatefulWidget {
  const OwnerFeatureArenaScreen({super.key});

  @override
  State<OwnerFeatureArenaScreen> createState() =>
      _OwnerFeatureArenaScreenState();
}

class _OwnerFeatureArenaScreenState extends State<OwnerFeatureArenaScreen> {
  late final ArenaModel  _arena;
  late final OwnerController _ctrl;

  _Plan?   _selected;
  int      _step = 0; // 0 = select plan, 1 = payment, 2 = submitted

  @override
  void initState() {
    super.initState();
    _arena = Get.arguments as ArenaModel;
    _ctrl  = Get.find<OwnerController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.darkTextPrimary),
          onPressed: () => _step > 0 && _step < 2
              ? setState(() => _step--)
              : Get.back(),
        ),
        title: Text(
          _step == 2 ? 'Request Submitted' : 'Boost Arena',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 17, fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: switch (_step) {
          0 => _PlanSelectionStep(
              key: const ValueKey(0),
              arena: _arena,
              selected: _selected,
              onSelect: (p) => setState(() => _selected = p),
              onNext: () {
                if (_selected == null) {
                  Get.snackbar('Select a plan', 'Please choose a plan first',
                      backgroundColor: AppColors.darkCard,
                      colorText: AppColors.warning);
                  return;
                }
                setState(() => _step = 1);
              },
            ),
          1 => _PaymentStep(
              key: const ValueKey(1),
              arena: _arena,
              plan: _selected!,
              onSubmit: _submit,
            ),
          _ => _SuccessStep(
              key: const ValueKey(2),
              arena: _arena,
              plan: _selected!,
            ),
        },
      ),
    );
  }

  void _submit() {
    _ctrl.submitFeaturedRequest(_arena.id, _selected!.days, _selected!.price);
    setState(() => _step = 2);
  }
}

// ── Step 1: Plan selection ────────────────────────────────────────────────────

class _PlanSelectionStep extends StatelessWidget {
  const _PlanSelectionStep({
    super.key,
    required this.arena,
    required this.selected,
    required this.onSelect,
    required this.onNext,
  });
  final ArenaModel arena;
  final _Plan?    selected;
  final void Function(_Plan) onSelect;
  final VoidCallback          onNext;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            // Arena card
            _ArenaPreviewCard(arena: arena),
            const SizedBox(height: 20),

            // What does featured mean
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFF59E0B).withValues(alpha: 0.12),
                    const Color(0xFFF59E0B).withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.bolt_rounded,
                      color: Color(0xFFF59E0B), size: 18),
                  SizedBox(width: 6),
                  Text('What Featured Does',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 13, fontWeight: FontWeight.w700,
                          color: Color(0xFFF59E0B))),
                ]),
                const SizedBox(height: 8),
                ...[
                  '⭐  Pinned at the top of search & home results',
                  '🏷️  "Featured" badge on your arena card',
                  '📈  Up to 5× more profile views',
                  '🎯  Priority placement in city filters',
                ].map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(t,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontSize: 12, color: AppColors.darkTextSecondary)),
                    )),
              ]),
            ),
            const SizedBox(height: 20),

            const Text('Choose a Plan',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 15, fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary)),
            const SizedBox(height: 12),

            // Plan cards — 2 column grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: _plans.map((p) {
                final isSelected = selected?.days == p.days;
                return GestureDetector(
                  onTap: () => onSelect(p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.darkBorder,
                        width: isSelected ? 2 : 0.5,
                      ),
                    ),
                    child: Stack(children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          // Tag badge
                          if (p.tag.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(p.tag,
                                  style: const TextStyle(fontFamily: 'Poppins',
                                      fontSize: 8, fontWeight: FontWeight.w800,
                                      color: Colors.white)),
                            ),
                          Text(p.label,
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 13, fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.darkTextPrimary)),
                          const SizedBox(height: 4),
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                            Text('${p.days}',
                                style: TextStyle(fontFamily: 'Poppins',
                                    fontSize: 28, fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.darkTextPrimary)),
                            const SizedBox(width: 2),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 5),
                              child: Text('days',
                                  style: TextStyle(fontFamily: 'Poppins',
                                      fontSize: 12,
                                      color: AppColors.darkTextHint)),
                            ),
                          ]),
                          const Spacer(),
                          Text('PKR ${p.price.toStringAsFixed(0)}',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.darkTextSecondary)),
                          Text(
                            'PKR ${(p.price / p.days).toStringAsFixed(0)}/day',
                            style: const TextStyle(fontFamily: 'Poppins',
                                fontSize: 10, color: AppColors.darkTextHint),
                          ),
                        ]),
                      ),
                      // Check mark when selected
                      if (isSelected)
                        Positioned(
                          top: 10, right: 10,
                          child: Container(
                            width: 22, height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                color: Colors.white, size: 14),
                          ),
                        ),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),

      // CTA
      _BottomBar(
        label: selected == null
            ? 'Select a Plan to Continue'
            : 'Continue — PKR ${selected!.price.toStringAsFixed(0)}',
        enabled: selected != null,
        onTap: onNext,
      ),
    ]);
  }
}

// ── Step 2: Payment ───────────────────────────────────────────────────────────

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    super.key,
    required this.arena,
    required this.plan,
    required this.onSubmit,
  });
  final ArenaModel   arena;
  final _Plan        plan;
  final VoidCallback onSubmit;

  // Platform JazzCash number for featured payments
  static const _platformJazzcash = '03001234567';
  static const _platformAccount  = 'Your Arena Pvt Ltd';

  @override
  Widget build(BuildContext context) {
    final expiryDate = DateTime.now().add(Duration(days: plan.days));
    final expiryStr  =
        '${expiryDate.day}/${expiryDate.month}/${expiryDate.year}';

    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorder, width: 0.5),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Order Summary',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary)),
                const SizedBox(height: 12),
                _SummaryRow('Arena',    arena.name),
                _SummaryRow('Plan',     '${plan.label} — ${plan.days} days'),
                _SummaryRow('Featured until', expiryStr),
                const Divider(height: 20, color: AppColors.darkBorder),
                Row(children: [
                  const Text('Total Amount',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 13, fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary)),
                  const Spacer(),
                  Text('PKR ${plan.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 18, fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ]),
              ]),
            ),
            const SizedBox(height: 16),

            // Payment instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorder, width: 0.5),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.payment_rounded,
                      color: AppColors.primary, size: 18),
                  SizedBox(width: 8),
                  Text('Payment via JazzCash',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 13, fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary)),
                ]),
                const SizedBox(height: 14),
                _PaymentDetail(
                    label: 'Send to',
                    value: _platformJazzcash,
                    highlight: true),
                _PaymentDetail(label: 'Account Name', value: _platformAccount),
                _PaymentDetail(
                    label: 'Amount',
                    value: 'PKR ${plan.price.toStringAsFixed(0)}',
                    highlight: true),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.warning, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'After sending payment, tap "Submit Request" below. '
                        'Admin will verify and activate your feature within 24 hours.',
                        style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.warning),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 16),

            // Steps
            _SectionTitle('How it works'),
            const SizedBox(height: 10),
            ..._steps.map((s) => _StepRow(
                number: s.$1, text: s.$2)),
          ],
        ),
      ),

      _BottomBar(
        label: 'Submit Request — PKR ${plan.price.toStringAsFixed(0)}',
        enabled: true,
        onTap: onSubmit,
        gradient: true,
      ),
    ]);
  }

  static const _steps = [
    (1, 'Send PKR payment to the JazzCash number above'),
    (2, 'Tap "Submit Request" — admin will verify payment'),
    (3, 'Your arena goes featured within 24 hours of approval'),
    (4, 'Featured badge appears on all listings for your chosen duration'),
  ];
}

// ── Step 3: Success ───────────────────────────────────────────────────────────

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({super.key, required this.arena, required this.plan});
  final ArenaModel arena;
  final _Plan     plan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: AppColors.primary, size: 50),
          ),
          const SizedBox(height: 24),
          const Text('Request Submitted!',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 22, fontWeight: FontWeight.w800,
                  color: AppColors.darkTextPrimary)),
          const SizedBox(height: 10),
          Text(
            '"${arena.name}" — ${plan.label} (${plan.days} days)\n'
            'PKR ${plan.price.toStringAsFixed(0)}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 14, color: AppColors.darkTextSecondary),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(children: [
              _TimelineRow(
                icon: Icons.pending_actions_rounded,
                color: AppColors.warning,
                text: 'Payment under review by admin',
              ),
              _TimelineRow(
                icon: Icons.verified_rounded,
                color: AppColors.primary,
                text: 'Featured activated within 24 hours',
              ),
              _TimelineRow(
                icon: Icons.bolt_rounded,
                color: Color(0xFFF59E0B),
                text: 'Your arena appears at the top of all listings',
                last: true,
              ),
            ]),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: Get.back,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text('Back to Arena',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _ArenaPreviewCard extends StatelessWidget {
  const _ArenaPreviewCard({required this.arena});
  final ArenaModel arena;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(sportIcon(arena.sport),
              color: AppColors.primary, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(arena.name,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary)),
          Text('${arena.area}, ${arena.city}  •  ${arena.sport}',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextHint)),
          Text('${arena.courts.length} courts  •  ${arena.rating} ★',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.darkTextSecondary)),
        ])),
        if (arena.isFeatured)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('⭐ ${arena.featuredDaysLeft}d left',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: Color(0xFFF59E0B))),
          ),
      ]),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(label,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, color: AppColors.darkTextSecondary)),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary)),
      ]),
    );
  }
}

class _PaymentDetail extends StatelessWidget {
  const _PaymentDetail(
      {required this.label, required this.value, this.highlight = false});
  final String label, value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(
          width: 110,
          child: Text(label,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextSecondary)),
        ),
        Text(value,
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 13, fontWeight: FontWeight.w700,
                color: highlight ? AppColors.primary : AppColors.darkTextPrimary)),
      ]),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(child: Text('$number',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: AppColors.primary))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, color: AppColors.darkTextSecondary))),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 14, fontWeight: FontWeight.w700,
            color: AppColors.darkTextPrimary));
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.color,
    required this.text,
    this.last = false,
  });
  final IconData icon;
  final Color    color;
  final String   text;
  final bool     last;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        if (!last)
          Container(
              width: 1.5, height: 20,
              color: AppColors.darkBorder),
      ]),
      const SizedBox(width: 12),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 7, bottom: 8),
          child: Text(text,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.darkTextSecondary)),
        ),
      ),
    ]);
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.label,
    required this.enabled,
    required this.onTap,
    this.gradient = false,
  });
  final String label;
  final bool enabled, gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: AppColors.darkCard,
        border: Border(
            top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            gradient: enabled && gradient ? AppColors.accentGradient : null,
            color: enabled
                ? (gradient ? null : AppColors.primary)
                : AppColors.darkBorder,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: enabled ? Colors.white : AppColors.darkTextHint)),
        ),
      ),
    );
  }
}
