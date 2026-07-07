import 'package:flutter/material.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/shared/models/arena_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  ArenaImage — renders an arena's cover photo, or a sport-icon placeholder
///  when no image is available.
///
///  Usage:
///    ArenaImage(arena: arena, height: 120)
/// ─────────────────────────────────────────────────────────────────────────────

class ArenaImage extends StatelessWidget {
  const ArenaImage({
    super.key,
    required this.arena,
    required this.height,
    this.width,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
    this.iconSize = 52,
    this.iconOpacity = 0.2,
  });

  final ArenaModel arena;
  final double height;
  final double? width;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final double iconSize;
  final double iconOpacity;

  @override
  Widget build(BuildContext context) {
    final url = arena.coverImage;

    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(
          height: height,
          width: width ?? double.infinity,
          child: Image.network(
            url,
            fit: fit,
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return _placeholder(showSpinner: true);
            },
            errorBuilder: (_, __, ___) => _placeholder(),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: _placeholder(),
    );
  }

  Widget _placeholder({bool showSpinner = false}) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: AppColors.darkCardAlt,
      child: Center(
        child: showSpinner
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              )
            : Icon(
                sportIcon(arena.sport),
                size: iconSize,
                color: AppColors.accent.withValues(alpha: iconOpacity),
              ),
      ),
    );
  }
}
