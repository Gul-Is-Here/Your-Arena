import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/booking_model.dart';

/// Phase 0-4: mock scanner UI — simulates QR scan from confirmed bookings.
/// Phase 5: replace [_MockScannerView] with mobile_scanner's CameraPreview.
///
/// QR format: "YA:B:{bookingId}" — decoded in [_parseBookingId].
class OwnerQrScannerScreen extends StatefulWidget {
  const OwnerQrScannerScreen({super.key});

  @override
  State<OwnerQrScannerScreen> createState() =>
      _OwnerQrScannerScreenState();
}

class _OwnerQrScannerScreenState extends State<OwnerQrScannerScreen>
    with SingleTickerProviderStateMixin {
  late final OwnerController _ctrl;
  late final AnimationController _scanLineCtrl;

  // Scan state
  BookingModel? _scannedBooking;
  String? _errorMsg;
  bool _isScanning = true;

  // Manual entry
  final _manualCtrl = TextEditingController();
  bool _showManualEntry = false;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<OwnerController>();
    _scanLineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _scanLineCtrl.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  // ── QR decode helper ──────────────────────────────────────────────────────

  String? _parseBookingId(String raw) {
    // Expected format: "YA:B:{bookingId}"
    if (raw.startsWith('YA:B:')) return raw.substring(5);
    // Fallback: bare booking ID
    return raw.trim().isNotEmpty ? raw.trim() : null;
  }

  void _onQrDetected(String raw) {
    final id = _parseBookingId(raw);
    if (id == null) {
      setState(() {
        _errorMsg = 'Invalid QR code';
        _scannedBooking = null;
      });
      return;
    }

    final booking = _ctrl.allOwnerBookings
        .firstWhereOrNull((b) => b.id == id);

    if (booking == null) {
      setState(() {
        _errorMsg = 'Booking "$id" not found in your arenas';
        _scannedBooking = null;
      });
      return;
    }

    if (booking.status != 'confirmed') {
      setState(() {
        _errorMsg = 'Booking is ${booking.status}, not confirmed';
        _scannedBooking = null;
      });
      return;
    }

    setState(() {
      _scannedBooking = booking;
      _errorMsg = null;
      _isScanning = false;
    });
  }

  void _reset() => setState(() {
    _scannedBooking = null;
    _errorMsg = null;
    _isScanning = true;
    _showManualEntry = false;
    _manualCtrl.clear();
  });

  // ── Simulate scan (picks first confirmed booking for demo) ────────────────

  void _simulateScan() {
    final confirmed = _ctrl.allOwnerBookings
        .where((b) => b.status == 'confirmed')
        .toList();
    if (confirmed.isEmpty) {
      setState(() => _errorMsg = 'No confirmed bookings to simulate');
      return;
    }
    // Pick first non-checked-in booking if available, else first confirmed
    final target = confirmed.firstWhereOrNull((b) => !b.isCheckedIn)
        ?? confirmed.first;
    _onQrDetected('YA:B:${target.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: GestureDetector(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_rounded,
              color: Colors.white),
        ),
        title: const Text('Scan Customer QR',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () =>
                setState(() => _showManualEntry = !_showManualEntry),
            child: Text(
              _showManualEntry ? 'Camera' : 'Manual',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.accent),
            ),
          ),
        ],
      ),
      body: _scannedBooking != null
          ? _CheckInView(
              booking: _scannedBooking!,
              ctrl: _ctrl,
              onReset: _reset,
            )
          : Column(children: [
              // ── Scanner viewfinder ───────────────────────────────────
              Expanded(
                flex: 3,
                child: _showManualEntry
                    ? _ManualEntryView(
                        ctrl: _manualCtrl,
                        onSubmit: _onQrDetected,
                      )
                    : _MockScannerView(
                        scanLineCtrl: _scanLineCtrl,
                        errorMsg: _errorMsg,
                        onSimulate: _simulateScan,
                      ),
              ),

              // ── Confirmed bookings list (tap to select) ──────────────
              Expanded(
                flex: 2,
                child: _ConfirmedBookingsList(
                  ctrl: _ctrl,
                  onSelect: (b) => _onQrDetected('YA:B:${b.id}'),
                ),
              ),
            ]),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _fmtT(TimeOfDay t) {
  final h      = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$h:${t.minute.toString().padLeft(2, '0')} $suffix';
}

// ── Mock scanner viewfinder ───────────────────────────────────────────────────

class _MockScannerView extends StatelessWidget {
  const _MockScannerView({
    required this.scanLineCtrl,
    required this.errorMsg,
    required this.onSimulate,
  });
  final AnimationController scanLineCtrl;
  final String? errorMsg;
  final VoidCallback onSimulate;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Simulated camera background
        Container(color: const Color(0xFF0D1117)),

        // Subtle grid to imply camera feed
        CustomPaint(painter: _GridPainter()),

        // Dark overlay with cut-out frame
        CustomPaint(painter: _OverlayPainter()),

        // Animated scan line inside the frame
        Center(
          child: SizedBox(
            width: 240, height: 240,
            child: AnimatedBuilder(
              animation: scanLineCtrl,
              builder: (_, __) => Stack(children: [
                // Corner marks
                ..._corners(),
                // Scan line
                Positioned(
                  top: 240 * scanLineCtrl.value,
                  left: 0, right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.accent,
                          AppColors.accent,
                          Colors.transparent,
                        ],
                        stops: const [0, 0.2, 0.8, 1],
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),

        // Error bubble
        if (errorMsg != null)
          Positioned(
            bottom: 16, left: 24, right: 24,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(errorMsg!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Colors.white)),
            ),
          ),

        // Simulate scan button (Phase 0-4 only)
        Positioned(
          top: 16, left: 0, right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Phase 0–4 mock  •  real camera in Phase 5',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white54),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: errorMsg != null ? 72 : 16,
          left: 0, right: 0,
          child: Center(
            child: GestureDetector(
              onTap: onSimulate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.qr_code_scanner_rounded,
                      color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text('Simulate Scan',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _corners() {
    const size = 22.0;
    const thickness = 3.0;
    const color = AppColors.accent;
    return [
      // Top-left
      Positioned(top: 0, left: 0, child: _Corner(size, thickness, color, 0)),
      // Top-right
      Positioned(top: 0, right: 0, child: _Corner(size, thickness, color, 1)),
      // Bottom-left
      Positioned(bottom: 0, left: 0, child: _Corner(size, thickness, color, 2)),
      // Bottom-right
      Positioned(
          bottom: 0, right: 0, child: _Corner(size, thickness, color, 3)),
    ];
  }
}

class _Corner extends StatelessWidget {
  const _Corner(this.size, this.thickness, this.color, this.quadrant);
  final double size, thickness;
  final Color color;
  final int quadrant; // 0=TL 1=TR 2=BL 3=BR

  @override
  Widget build(BuildContext context) {
    final top = quadrant == 0 || quadrant == 1;
    final left = quadrant == 0 || quadrant == 2;
    return SizedBox(
      width: size, height: size,
      child: Stack(children: [
        // Horizontal bar
        Positioned(
          top: top ? 0 : null,
          bottom: top ? null : 0,
          left: left ? 0 : null,
          right: left ? null : 0,
          child: Container(
              width: size, height: thickness, color: color),
        ),
        // Vertical bar
        Positioned(
          top: top ? 0 : null,
          bottom: top ? null : 0,
          left: left ? 0 : null,
          right: left ? null : 0,
          child: Container(
              width: thickness, height: size, color: color),
        ),
      ]),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 0.5;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _OverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const frameSize = 240.0;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rect = Rect.fromCenter(
        center: Offset(cx, cy), width: frameSize, height: frameSize);

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.zero))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: 0.7),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..color = AppColors.accent.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Manual entry ──────────────────────────────────────────────────────────────

class _ManualEntryView extends StatelessWidget {
  const _ManualEntryView({required this.ctrl, required this.onSubmit});
  final TextEditingController ctrl;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.darkBg,
    padding: const EdgeInsets.all(24),
    child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
      const Icon(Icons.keyboard_rounded,
          size: 48, color: AppColors.darkTextHint),
      const SizedBox(height: 16),
      const Text('Enter Booking ID manually',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
      const SizedBox(height: 20),
      TextField(
        controller: ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.none,
        style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: AppColors.darkTextPrimary,
            letterSpacing: 1),
        decoration: InputDecoration(
          hintText: 'e.g. b1',
          hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppColors.darkTextHint),
          filled: true,
          fillColor: AppColors.darkCard,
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
            borderSide: BorderSide(
                color: AppColors.accent, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search_rounded,
                color: AppColors.accent),
            onPressed: () => onSubmit(ctrl.text),
          ),
        ),
        onSubmitted: onSubmit,
      ),
    ]),
  );
}

// ── Confirmed bookings list ───────────────────────────────────────────────────

class _ConfirmedBookingsList extends StatelessWidget {
  const _ConfirmedBookingsList(
      {required this.ctrl, required this.onSelect});
  final OwnerController ctrl;
  final ValueChanged<BookingModel> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkBg,
        border: Border(
            top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(children: [
            const Icon(Icons.event_available_rounded,
                size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Confirmed bookings — tap to check in',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkTextSecondary)),
            ),
          ]),
        ),
        // List
        Expanded(
          child: Obx(() {
            final confirmed = ctrl.allOwnerBookings
                .where((b) => b.status == 'confirmed')
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date));
            if (confirmed.isEmpty) {
              return const Center(
                child: Text('No confirmed bookings',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.darkTextHint)),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: confirmed.length,
              itemBuilder: (_, i) =>
                  _BookingTile(booking: confirmed[i], onTap: onSelect),
            );
          }),
        ),
      ]),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking, required this.onTap});
  final BookingModel booking;
  final ValueChanged<BookingModel> onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => onTap(booking),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: booking.isCheckedIn
            ? const Color(0xFF10B981).withValues(alpha: 0.07)
            : AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: booking.isCheckedIn
              ? const Color(0xFF10B981).withValues(alpha: 0.4)
              : AppColors.darkBorder,
          width: 0.5,
        ),
      ),
      child: Row(children: [
        // Status icon
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: booking.isCheckedIn
                ? const Color(0xFF10B981).withValues(alpha: 0.1)
                : AppColors.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            booking.isCheckedIn
                ? Icons.check_circle_rounded
                : Icons.qr_code_rounded,
            size: 18,
            color: booking.isCheckedIn
                ? const Color(0xFF10B981)
                : AppColors.accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(booking.arenaName,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary)),
            Text(
              '${booking.courtNames}  •  '
              '${booking.date.day}/${booking.date.month}  '
              '${_fmtT(booking.startTimeOfDay)}–${_fmtT(booking.endTimeOfDay)}',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint),
            ),
          ],
        )),
        // Price + status
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(CurrencyFormatter.format(booking.totalPrice),
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
          const SizedBox(height: 2),
          Text(
            booking.isCheckedIn ? 'Checked In' : 'Tap to scan',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: booking.isCheckedIn
                    ? const Color(0xFF10B981)
                    : AppColors.darkTextHint),
          ),
        ]),
      ]),
    ),
  );
}

// ── Check-in result view ──────────────────────────────────────────────────────

class _CheckInView extends StatelessWidget {
  const _CheckInView({
    required this.booking,
    required this.ctrl,
    required this.onReset,
  });
  final BookingModel booking;
  final OwnerController ctrl;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Success banner ────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Icon(Icons.qr_code_scanner_rounded,
                color: Colors.white, size: 28),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('QR Code Scanned!',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                Text('Verify details and check in the customer.',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Colors.white70)),
              ]),
            ),
          ]),
        ),

        const SizedBox(height: 20),

        // ── Booking card ──────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.darkBorder, width: 0.5),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            _Detail('Booking ID',
                booking.id.toUpperCase(),
                icon: Icons.confirmation_number_rounded,
                color: AppColors.accent),
            const _HR(),
            _Detail('Arena', booking.arenaName,
                icon: Icons.stadium_rounded,
                color: AppColors.primary),
            const _HR(),
            _Detail('Courts', booking.courtNames,
                icon: Icons.sports_rounded),
            const _HR(),
            _Detail('Date',
                '${booking.date.day}/${booking.date.month}/${booking.date.year}',
                icon: Icons.calendar_today_rounded),
            const _HR(),
            _Detail(
              'Time',
              '${_fmtT(booking.startTimeOfDay)} – '
                  '${_fmtT(booking.endTimeOfDay)}',
              icon: Icons.schedule_rounded,
            ),
            const _HR(),
            _Detail('Total', CurrencyFormatter.format(booking.totalPrice),
                icon: Icons.payments_rounded,
                color: AppColors.primary,
                bold: true),
            const _HR(),
            _Detail('Remaining (collect now)',
                CurrencyFormatter.format(
                    booking.totalPrice - booking.advanceAmount),
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.warning,
                bold: true),
          ]),
        ),

        const SizedBox(height: 24),

        // ── Check-in / already done ───────────────────────────────────
        Obx(() {
          final live = ctrl.allOwnerBookings
              .firstWhereOrNull((b) => b.id == booking.id);
          final checkedIn = live?.isCheckedIn ?? booking.isCheckedIn;

          if (checkedIn) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4)),
              ),
              child: const Column(children: [
                Icon(Icons.check_circle_rounded,
                    color: Color(0xFF10B981), size: 48),
                SizedBox(height: 10),
                Text('Customer Checked In!',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981))),
                SizedBox(height: 4),
                Text('Booking is now active. Enjoy the game!',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.darkTextHint)),
              ]),
            );
          }

          return SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => ctrl.checkInBooking(booking.id),
              icon: const Icon(Icons.how_to_reg_rounded, size: 20),
              label: const Text('Check In Customer',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          );
        }),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: const Text('Scan Another',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.darkTextSecondary,
              side: const BorderSide(color: AppColors.darkBorder),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),

        const SizedBox(height: 32),
      ]),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value,
      {this.icon = Icons.circle,
      this.color = AppColors.darkTextSecondary,
      this.bold = false});
  final String label, value;
  final IconData icon;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Icon(icon, size: 15, color: color.withValues(alpha: 0.8)),
      const SizedBox(width: 10),
      Text(label,
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.darkTextHint)),
      const Spacer(),
      Flexible(
        child: Text(value,
            textAlign: TextAlign.right,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight:
                    bold ? FontWeight.w700 : FontWeight.w500,
                color:
                    bold ? color : AppColors.darkTextPrimary)),
      ),
    ]),
  );
}

class _HR extends StatelessWidget {
  const _HR();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: AppColors.darkBorder);
}
