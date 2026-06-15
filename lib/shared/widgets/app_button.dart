import 'package:flutter/material.dart';
import 'package:your_arena/core/theme/app_colors.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.enabled = true,
    this.gradient,
    this.height = 52,
    this.fontSize = 15,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool enabled;
  final LinearGradient? gradient;
  final double height;
  final double fontSize;
  final IconData? icon;

  // ── Outline variant ────────────────────────────────────────────────────────
  factory AppButton.outline({
    Key? key,
    required String label,
    required VoidCallback? onTap,
    bool isLoading = false,
    Color color = AppColors.primary,
    double height = 52,
    IconData? icon,
  }) => _OutlineButton(
    key: key, label: label, onTap: onTap,
    isLoading: isLoading, color: color, height: height, icon: icon,
  );

  // ── Ghost / text variant ───────────────────────────────────────────────────
  factory AppButton.ghost({
    Key? key,
    required String label,
    required VoidCallback? onTap,
    Color color = AppColors.primary,
  }) => _GhostButton(key: key, label: label, onTap: onTap, color: color);

  @override
  Widget build(BuildContext context) {
    final grad = gradient ?? AppColors.primaryGradient;
    return GestureDetector(
      onTap: (enabled && !isLoading) ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: height,
        decoration: BoxDecoration(
          gradient: enabled ? grad : null,
          color: enabled ? null : AppColors.darkBorder,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: isLoading
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: AppColors.darkBg,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: AppColors.darkBg),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: enabled ? AppColors.darkBg : AppColors.darkTextHint,
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }
}

class _OutlineButton extends AppButton {
  const _OutlineButton({
    super.key,
    required super.label,
    required super.onTap,
    super.isLoading,
    this.color = AppColors.primary,
    super.height,
    super.icon,
  }) : super(enabled: true);

  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: (!isLoading) ? onTap : null,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: isLoading
          ? SizedBox(
              width: 22, height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 15,
                    fontWeight: FontWeight.w600, color: color,
                  ),
                ),
              ],
            ),
      ),
    ),
  );
}

class _GhostButton extends AppButton {
  const _GhostButton({
    super.key,
    required super.label,
    required super.onTap,
    this.color = AppColors.primary,
  }) : super(enabled: true);

  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins', fontSize: 14,
          fontWeight: FontWeight.w500, color: color,
          decoration: TextDecoration.underline,
          decorationColor: color,
        ),
      ),
    ),
  );
}
