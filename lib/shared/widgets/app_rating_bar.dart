import 'package:flutter/material.dart';
import 'package:your_arena/core/theme/app_colors.dart';

class AppRatingBar extends StatelessWidget {
  const AppRatingBar.display({
    super.key,
    required this.rating,
    this.size = 14,
    this.showLabel = true,
    this.reviewCount,
  }) : interactive = false, onRatingChanged = null;

  const AppRatingBar.interactive({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.size = 28,
  }) : interactive = true, showLabel = false, reviewCount = null;

  final double rating;
  final double size;
  final bool showLabel;
  final int? reviewCount;
  final bool interactive;
  final void Function(double)? onRatingChanged;

  @override
  Widget build(BuildContext context) {
    if (interactive) return _Interactive(rating: rating, size: size, onChanged: onRatingChanged!);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          final filled = i < rating.floor();
          final half   = !filled && i < rating;
          return Icon(
            filled ? Icons.star_rounded : (half ? Icons.star_half_rounded : Icons.star_outline_rounded),
            color: AppColors.warning, size: size,
          );
        }),
        if (showLabel) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontFamily: 'Poppins', fontSize: size * 0.85,
              fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary,
            ),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: 3),
            Text(
              '($reviewCount)',
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: size * 0.78,
                color: AppColors.darkTextHint,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Interactive extends StatelessWidget {
  const _Interactive({required this.rating, required this.size, required this.onChanged});
  final double rating;
  final double size;
  final void Function(double) onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) => GestureDetector(
      onTap: () => onChanged((i + 1).toDouble()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Icon(
          i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: AppColors.warning, size: size,
        ),
      ),
    )),
  );
}
