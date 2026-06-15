import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

class PaymentInstructionsScreen extends StatelessWidget {
  const PaymentInstructionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl  = Get.find<BookingController>();
    final arena = ctrl.selectedArena.value!;
    final advance = ctrl.totalAmount * 0.4;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(title: const Text('Payment Instructions'),
          leading: GestureDetector(onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded))),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Amount to pay
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(children: [
                    const Text('Pay This Amount Now', style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 13, color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(CurrencyFormatter.format(advance), style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 32,
                      fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('40% of ${CurrencyFormatter.format(ctrl.totalAmount)} total',
                      style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 12, color: Colors.white70)),
                  ]),
                ),

                const SizedBox(height: 20),

                const Text('Send to Owner JazzCash', style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                const SizedBox(height: 10),

                // JazzCash details
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.darkBorder, width: 0.5)),
                  child: Column(children: [
                    _CopyRow(label: 'Account Title', value: arena.accountTitle),
                    const Divider(color: AppColors.darkBorder, height: 20),
                    _CopyRow(label: 'JazzCash Number', value: arena.jazzcashNumber),
                  ]),
                ),

                const SizedBox(height: 20),

                // Steps
                const Text('How to Pay', style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                const SizedBox(height: 10),

                _Step('1', 'Open JazzCash or your mobile banking app'),
                _Step('2', 'Send ${CurrencyFormatter.format(advance)} to the number above'),
                _Step('3', 'Note the transaction ID from the confirmation SMS'),
                _Step('4', 'Take a screenshot of the payment confirmation'),
                _Step('5', 'Upload the screenshot on the next screen', isLast: true),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
                  ),
                  child: const Row(children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
                    SizedBox(width: 8),
                    Expanded(child: Text(
                      'Your booking is not confirmed until the owner verifies your payment. This usually takes within 2 hours.',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                          color: AppColors.darkTextSecondary, height: 1.5),
                    )),
                  ]),
                ),
              ]),
            ),
          ),

          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16,
                MediaQuery.of(context).padding.bottom + 12),
            decoration: const BoxDecoration(
              color: AppColors.darkNavBar,
              border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
            ),
            child: AppButton(
              label: "I've Paid — Upload Screenshot",
              onTap: ctrl.proceedToScreenshotUpload,
              icon: Icons.upload_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) => Row(children: [
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 11, color: AppColors.darkTextHint)),
      Text(value, style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary)),
    ]),
    const Spacer(),
    GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        AppSnackbar.success('Copied to clipboard');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(children: [
          Icon(Icons.copy_rounded, color: AppColors.primary, size: 14),
          SizedBox(width: 4),
          Text('Copy', style: TextStyle(fontFamily: 'Poppins',
              fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  ]);
}

class _Step extends StatelessWidget {
  const _Step(this.num, this.text, {this.isLast = false});
  final String num, text;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 24, height: 24,
        decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient, shape: BoxShape.circle),
        child: Center(child: Text(num, style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)))),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: const TextStyle(
        fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkTextSecondary, height: 1.5))),
    ]),
  );
}
