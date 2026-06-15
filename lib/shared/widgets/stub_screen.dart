import 'package:flutter/material.dart';
import 'package:your_arena/core/theme/app_colors.dart';

/// Generic placeholder for screens not yet built.
class StubScreen extends StatelessWidget {
  const StubScreen({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.darkBg,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.construction_rounded,
                color: AppColors.primary, size: 34),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 18,
              fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coming in the next phase',
            style: TextStyle(
              fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkTextHint,
            ),
          ),
        ],
      ),
    ),
  );
}
