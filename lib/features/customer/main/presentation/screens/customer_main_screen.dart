import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/customer/home/presentation/screens/customer_home_screen.dart';
import 'package:your_arena/features/customer/search/presentation/screens/customer_search_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/my_bookings_screen.dart';
import 'package:your_arena/features/customer/profile/presentation/screens/customer_profile_screen.dart';
import 'package:get/get.dart';
import 'package:your_arena/features/customer/chat/presentation/controllers/chat_controller.dart';
import 'package:your_arena/features/customer/chat/presentation/screens/chat_inbox_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});
  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _index = 0;

  static const _pages = [
    CustomerHomeScreen(),
    CustomerSearchScreen(),
    MyBookingsScreen(),
    ChatInboxScreen(),
    CustomerProfileScreen(),
  ];

  void _onTap(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: _BottomNav(current: _index, onTap: _onTap),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.current, required this.onTap});
  final int current;
  final void Function(int) onTap;

  static const _items = [
    (icon: Icons.home_outlined,               active: Icons.home_rounded,           label: 'Home'),
    (icon: Icons.search_rounded,              active: Icons.search_rounded,          label: 'Search'),
    (icon: Icons.calendar_today_outlined,     active: Icons.calendar_today_rounded,  label: 'Bookings'),
    (icon: Icons.chat_bubble_outline_rounded, active: Icons.chat_bubble_rounded,     label: 'Chat'),
    (icon: Icons.person_outline_rounded,      active: Icons.person_rounded,          label: 'Profile'),
  ];

  // Index of the Chat tab
  static const _chatIdx = 3;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    // Watch unread count reactively
    final chatCtrl = Get.find<ChatController>();
    return Obx(() {
      final unread = chatCtrl.totalUnread;
      return Container(
        padding: EdgeInsets.only(bottom: bottom),
        decoration: const BoxDecoration(
          color: AppColors.darkNavBar,
          border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
        ),
        child: Row(
          children: List.generate(_items.length, (i) {
            final item   = _items[i];
            final active = i == current;
            final showBadge = i == _chatIdx && unread > 0;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              active ? item.active : item.icon,
                              color: active ? AppColors.primary : AppColors.darkTextHint,
                              size: 22,
                            ),
                          ),
                          if (showBadge)
                            Positioned(
                              right: 4, top: 0,
                              child: Container(
                                width: 14, height: 14,
                                decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.darkNavBar, width: 1.5)),
                                child: Center(
                                  child: Text('$unread',
                                      style: const TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 10,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                          color: active ? AppColors.primary : AppColors.darkTextHint,
                        ),
                        child: Text(item.label),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      );
    });
  }
}
