import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_chat_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class OwnerChatInboxScreen extends StatelessWidget {
  const OwnerChatInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OwnerChatController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Text('Messages',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        actions: [
          Obx(() {
            final count = ctrl.unreadCount;
            if (count == 0) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              child: Text('$count unread',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary)),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (ctrl.threads.isEmpty) {
          return _EmptyState();
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: ctrl.threads.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, color: AppColors.darkBorder, indent: 80),
          itemBuilder: (_, i) =>
              _OwnerThreadTile(thread: ctrl.threads[i], ctrl: ctrl),
        );
      }),
    );
  }
}

// ── Thread tile ───────────────────────────────────────────────────────────────

class _OwnerThreadTile extends StatelessWidget {
  const _OwnerThreadTile({required this.thread, required this.ctrl});
  final MockChatThread thread;
  final OwnerChatController ctrl;

  @override
  Widget build(BuildContext context) {
    final last = thread.lastMessage;
    // From owner's view: isMe == true means "customer sent", isMe == false means "I (owner) sent"
    final lastIsOwner = last != null && !last.isMe;

    return InkWell(
      onTap: () {
        ctrl.openThread(thread);
        Get.toNamed(AppRoutes.ownerChatThread, arguments: thread);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          // Customer avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52, height: 52,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(thread.customerInitials,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
              if (thread.hasUnread)
                Positioned(
                  right: 0, top: 0,
                  child: Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.darkBg, width: 2)),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 12),

          // Text info
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(thread.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: thread.hasUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppColors.darkTextPrimary)),
                ),
                if (last != null)
                  Text(_formatTime(last.timestamp),
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: thread.hasUnread
                              ? AppColors.primary
                              : AppColors.darkTextHint)),
              ]),
              const SizedBox(height: 2),
              // Arena name as subtitle
              Row(children: [
                const Icon(Icons.stadium_rounded,
                    size: 11, color: AppColors.accent),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(thread.arena.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w500)),
                ),
              ]),
              if (last != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  // "You: " prefix when owner sent the last message
                  if (lastIsOwner)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Text('You: ',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkTextSecondary)),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.done_all_rounded,
                          size: 14, color: AppColors.primary),
                    ),
                  Expanded(
                    child: Text(last.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: thread.hasUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: thread.hasUnread
                                ? AppColors.darkTextPrimary
                                : AppColors.darkTextSecondary)),
                  ),
                ]),
              ],
            ],
          )),
        ]),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.chat_bubble_outline_rounded,
            color: AppColors.accent, size: 40),
      ),
      const SizedBox(height: 20),
      const Text('No customer messages yet',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
      const SizedBox(height: 6),
      const Text(
          'Customers can contact you from the arena detail page',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextHint)),
    ]),
  );
}
