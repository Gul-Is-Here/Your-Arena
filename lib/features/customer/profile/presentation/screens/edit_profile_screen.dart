import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/constants/app_constants.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/validators.dart';
import 'package:your_arena/shared/widgets/app_button.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';
import 'package:your_arena/shared/widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController(text: 'Ahmed Khan');
  final _phoneCtrl = TextEditingController(text: '03001234567');
  String? _city = 'Karachi';
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 1000)); // Phase 5: Firestore update
    setState(() => _saving = false);
    AppSnackbar.success('Profile updated successfully');
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(title: const Text('Edit Profile'),
          leading: GestureDetector(onTap: Get.back,
              child: const Icon(Icons.arrow_back_rounded))),
      body: Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(children: [
                // Avatar
                Center(
                  child: Stack(alignment: Alignment.bottomRight, children: [
                    Container(width: 80, height: 80,
                      decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                      child: const Center(child: Text('AK', style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 26,
                        fontWeight: FontWeight.w700, color: Colors.white)))),
                    Container(width: 28, height: 28,
                      decoration: BoxDecoration(color: AppColors.darkCard,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.darkBg, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: AppColors.primary, size: 13)),
                  ]),
                ),
                const SizedBox(height: 24),

                AppTextField(
                  controller: _nameCtrl, label: 'Full Name',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 14),

                AppTextField.phone(controller: _phoneCtrl, label: 'Phone Number',
                    validator: Validators.phone),
                const SizedBox(height: 14),

                // City dropdown
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('City', style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                      fontWeight: FontWeight.w500, color: AppColors.darkTextSecondary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _city,
                    dropdownColor: AppColors.darkCard,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                        color: AppColors.darkTextPrimary),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.location_city_rounded,
                          size: 18, color: AppColors.darkTextHint),
                      filled: true, fillColor: AppColors.darkCard,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.darkBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.darkBorder)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                    ),
                    items: AppConstants.pakistanCities
                        .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _city = v),
                    validator: (v) => v == null ? 'Select a city' : null,
                  ),
                ]),
              ]),
            ),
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
            label: 'Save Changes',
            onTap: _save,
            isLoading: _saving,
            icon: Icons.save_rounded,
          ),
        ),
      ]),
    );
  }
}
