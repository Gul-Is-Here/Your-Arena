import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_chat_controller.dart';
import 'package:your_arena/features/owner/presentation/screens/owner_dashboard_screen.dart';
import 'package:your_arena/features/owner/presentation/screens/owner_bookings_screen.dart';
import 'package:your_arena/features/owner/presentation/screens/owner_chat_inbox_screen.dart';
import 'package:your_arena/features/owner/presentation/screens/owner_arenas_screen.dart';
import 'package:your_arena/features/owner/presentation/screens/owner_profile_screen.dart';

class OwnerMainScreen extends StatelessWidget {
  const OwnerMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl     = Get.find<OwnerController>();
    final chatCtrl = Get.find<OwnerChatController>();

    // Tab order: Dashboard | Bookings | Messages | Arenas | Profile
    // Earnings is accessible from the Dashboard earnings card and Profile menu.
    const screens = [
      OwnerDashboardScreen(),
      OwnerBookingsScreen(),
      OwnerChatInboxScreen(),
      OwnerArenasScreen(),
      OwnerProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Obx(() => IndexedStack(
        index: ctrl.selectedTabIndex.value,
        children: screens,
      )),
      bottomNavigationBar: Obx(() => _OwnerBottomNav(
        currentIndex: ctrl.selectedTabIndex.value,
        pendingCount: ctrl.pendingCount,
        chatUnread: chatCtrl.unreadCount,
        onTap: (i) => ctrl.selectedTabIndex.value = i,
      )),
    );
  }
}

class _OwnerBottomNav extends StatelessWidget {
  const _OwnerBottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.pendingCount,
    required this.chatUnread,
  });
  final int currentIndex;
  final int pendingCount;
  final int chatUnread;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: Icons.dashboard_rounded,      label: 'Dashboard'),
    (icon: Icons.calendar_month_rounded, label: 'Bookings'),
    (icon: Icons.chat_bubble_rounded,    label: 'Messages'),
    (icon: Icons.stadium_rounded,        label: 'Arenas'),
    (icon: Icons.person_rounded,         label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkNavBar,
        border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item     = _items[i];
              final selected = currentIndex == i;

              // Bookings tab (index 1) → pending approval badge (red)
              // Messages tab (index 2) → unread chat badge (primary blue)
              final badgeCount = i == 1
                  ? pendingCount
                  : i == 2
                      ? chatUnread
                      : 0;
              final badgeColor =
                  i == 1 ? AppColors.error : AppColors.primary;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(item.icon,
                              size: 22,
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.darkTextHint),
                          if (badgeCount > 0)
                            Positioned(
                              top: -4, right: -6,
                              child: Container(
                                width: 16, height: 16,
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    badgeCount > 9 ? '9+' : '$badgeCount',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(item.label,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: selected
                                ? AppColors.accent
                                : AppColors.darkTextHint,
                          )),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
