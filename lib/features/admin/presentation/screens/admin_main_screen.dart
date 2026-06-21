import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_arenas_screen.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_bookings_screen.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_settings_screen.dart';
import 'package:your_arena/features/admin/presentation/screens/admin_users_screen.dart';

/// Admin accent — violet/purple, distinct from customer (blue) and owner (emerald).
const kAdminAccent = Color(0xFF7C3AED);
const kAdminAccentLight = Color(0xFF8B5CF6);

class AdminMainScreen extends StatelessWidget {
  const AdminMainScreen({super.key});

  static const _screens = [
    AdminDashboardScreen(),
    AdminArenasScreen(),
    AdminUsersScreen(),
    AdminBookingsScreen(),
    AdminSettingsScreen(),
  ];

  static const _items = [
    (icon: Icons.dashboard_rounded,      label: 'Dashboard'),
    (icon: Icons.stadium_rounded,        label: 'Arenas'),
    (icon: Icons.people_rounded,         label: 'Users'),
    (icon: Icons.calendar_month_rounded, label: 'Bookings'),
    (icon: Icons.settings_rounded,       label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AdminController>();

    return Obx(() {
      final idx          = ctrl.selectedTabIndex.value;
      final pendingCount = ctrl.pendingArenaCount;

      return Scaffold(
        backgroundColor: AppColors.darkBg,
        body: IndexedStack(index: idx, children: _screens),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.darkNavBar,
            border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 60,
              child: Row(
                children: List.generate(_items.length, (i) {
                  final selected = idx == i;
                  final badge = i == 1 ? pendingCount : 0;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => ctrl.selectedTabIndex.value = i,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(clipBehavior: Clip.none, children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? kAdminAccent.withValues(alpha: 0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _items[i].icon,
                                size: 22,
                                color: selected
                                    ? kAdminAccentLight
                                    : AppColors.darkTextHint,
                              ),
                            ),
                            if (badge > 0)
                              Positioned(
                                top: -2, right: -4,
                                child: Container(
                                  width: 16, height: 16,
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text('$badge',
                                        style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white)),
                                  ),
                                ),
                              ),
                          ]),
                          const SizedBox(height: 2),
                          Text(_items[i].label,
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 9,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: selected
                                      ? kAdminAccentLight
                                      : AppColors.darkTextHint)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      );
    });
  }
}
