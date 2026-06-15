import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';
import 'package:your_arena/core/utils/validators.dart';

class ScreenshotUploadScreen extends StatelessWidget {
  const ScreenshotUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<BookingController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(title: const Text('Upload Payment Proof'),
          leading: GestureDetector(onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded))),
      body: Obx(() => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Payment Screenshot', style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
                const SizedBox(height: 10),

                // Upload area
                GestureDetector(
                  onTap: ctrl.pickScreenshot,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ctrl.screenshotPath.value != null
                            ? AppColors.primary : AppColors.darkBorder,
                        width: ctrl.screenshotPath.value != null ? 1.5 : 1,
                      ),
                    ),
                    child: ctrl.screenshotPath.value != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(fit: StackFit.expand, children: [
                            Image.file(File(ctrl.screenshotPath.value!), fit: BoxFit.cover),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.darkBg.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 40),
                              SizedBox(height: 8),
                              Text('Screenshot uploaded\nTap to change', textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                                    color: Colors.white, fontWeight: FontWeight.w500)),
                            ])),
                          ]),
                        )
                      : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.upload_file_rounded, color: AppColors.primary, size: 48),
                          SizedBox(height: 12),
                          Text('Tap to upload screenshot', style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 14, fontWeight: FontWeight.w500,
                              color: AppColors.darkTextSecondary)),
                          SizedBox(height: 4),
                          Text('JPG, PNG supported', style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 11, color: AppColors.darkTextHint)),
                        ]),
                  ),
                ),

                const SizedBox(height: 20),

                AppTextField(
                  controller: ctrl.transactionIdCtrl,
                  label: 'Transaction ID',
                  hint: 'e.g. JZC-2024-XXXXXXXX',
                  prefixIcon: Icons.confirmation_number_rounded,
                  validator: (v) => Validators.required(v, 'Transaction ID'),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
                  ),
                  child: const Row(children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.info, size: 16),
                    SizedBox(width: 8),
                    Expanded(child: Text(
                      'The transaction ID is in your JazzCash SMS confirmation. It starts with "JZC-"',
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
              label: 'Submit Payment Proof',
              onTap: ctrl.submitPaymentProof,
              isLoading: ctrl.isSubmitting.value,
              icon: Icons.send_rounded,
            ),
          ),
        ],
      )),
    );
  }
}
