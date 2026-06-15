import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:your_arena/core/theme/app_colors.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.inputFormatters,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;
  final TextCapitalization textCapitalization;

  // ── Password variant ───────────────────────────────────────────────────────
  factory AppTextField.password({
    Key? key,
    required TextEditingController controller,
    required String label,
    required ValueNotifier<bool> showPassword,
    String? Function(String?)? validator,
  }) => _PasswordField(
    key: key, controller: controller,
    label: label, showPassword: showPassword, validator: validator,
  );

  // ── Phone variant ──────────────────────────────────────────────────────────
  factory AppTextField.phone({
    Key? key,
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
  }) => AppTextField(
    key: key,
    controller: controller,
    label: label,
    hint: '03XXXXXXXXX',
    prefixIcon: Icons.phone_rounded,
    keyboardType: TextInputType.phone,
    validator: validator,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(11),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 13,
          fontWeight: FontWeight.w500, color: AppColors.darkTextSecondary,
        ),
      ),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        enabled: enabled,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        textCapitalization: textCapitalization,
        style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 14,
          color: AppColors.darkTextPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, size: 18, color: AppColors.darkTextHint)
              : null,
          suffixIcon: suffixIcon,
        ),
      ),
    ],
  );
}

class _PasswordField extends AppTextField {
  const _PasswordField({
    super.key,
    required super.controller,
    required super.label,
    required this.showPassword,
    super.validator,
  }) : super(prefixIcon: Icons.lock_outline_rounded);

  final ValueNotifier<bool> showPassword;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 13,
          fontWeight: FontWeight.w500, color: AppColors.darkTextSecondary,
        ),
      ),
      const SizedBox(height: 6),
      ValueListenableBuilder<bool>(
        valueListenable: showPassword,
        builder: (_, show, __) => TextFormField(
          controller: controller,
          obscureText: !show,
          validator: validator,
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 14,
            color: AppColors.darkTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outline_rounded,
                size: 18, color: AppColors.darkTextHint),
            suffixIcon: IconButton(
              icon: Icon(
                show ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                size: 18, color: AppColors.darkTextHint,
              ),
              onPressed: () => showPassword.value = !showPassword.value,
            ),
          ),
        ),
      ),
    ],
  );
}
