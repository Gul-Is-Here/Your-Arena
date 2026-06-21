import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/currency_formatter.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/widgets/app_rating_bar.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        title: const Text('My Favorites'),
        leading: GestureDetector(onTap: Get.back,
            child: const Icon(Icons.arrow_back_rounded)),
      ),
      body: Obx(() {
        final favs = ctrl.favoriteArenas;
        if (favs.isEmpty) {
          return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.favorite_border_rounded, color: AppColors.darkTextHint, size: 60),
            SizedBox(height: 14),
            Text('No favorites yet', style: TextStyle(fontFamily: 'Poppins',
                fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
            SizedBox(height: 4),
            Text('Heart an arena to save it here', style: TextStyle(fontFamily: 'Poppins',
                fontSize: 13, color: AppColors.darkTextHint)),
          ]));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favs.length,
          itemBuilder: (_, i) => _FavCard(arena: favs[i], ctrl: ctrl),
        );
      }),
    );
  }
}

class _FavCard extends StatelessWidget {
  const _FavCard({required this.arena, required this.ctrl});
  final ArenaModel arena;
  final HomeController ctrl;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.arenaDetail, arguments: arena),
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.darkBorder, width: 0.5)),
      child: Row(children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(color: AppColors.darkCardAlt,
              borderRadius: BorderRadius.circular(12)),
          child: Center(child: Icon(sportIcon(arena.sport),
              size: 32, color: AppColors.primary.withValues(alpha: 0.5))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(arena.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary)),
          const SizedBox(height: 3),
          Text('${arena.area}, ${arena.city}', style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 11, color: AppColors.darkTextHint)),
          const SizedBox(height: 5),
          Row(children: [
            AppRatingBar.display(rating: arena.rating, size: 11, showLabel: true),
            const Spacer(),
            Text('${CurrencyFormatter.format(arena.pricePerHour)}/hr',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                  fontWeight: FontWeight.w700, color: AppColors.primary)),
          ]),
        ])),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => ctrl.toggleFavorite(arena.id),
          child: const Icon(Icons.favorite_rounded, color: Colors.red, size: 22),
        ),
      ]),
    ),
  );
}
