import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/customer/chat/presentation/controllers/chat_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class ChatInboxScreen extends StatelessWidget {
  const ChatInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Lazily put if coming from IndexedStack (already put by binding at main)
    final ctrl = Get.find<ChatController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavBar,
        elevation: 0,
        centerTitle: false,
        title: const Text('Messages',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.darkTextSecondary),
            onPressed: () {}, // future: new chat
          ),
        ],
      ),
      body: Obx(() {
        if (ctrl.threads.isEmpty) {
          return _EmptyInbox();
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: ctrl.threads.length,
          separatorBuilder: (_, __) => const Divider(
              height: 1, color: AppColors.darkBorder, indent: 80),
          itemBuilder: (_, i) => _ThreadTile(thread: ctrl.threads[i], ctrl: ctrl),
        );
      }),
    );
  }
}

// ── Thread tile ───────────────────────────────────────────────────────────────

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.thread, required this.ctrl});
  final MockChatThread thread;
  final ChatController ctrl;

  @override
  Widget build(BuildContext context) {
    final last = thread.lastMessage;
    return InkWell(
      onTap: () {
        ctrl.openThread(thread);
        Get.toNamed(AppRoutes.chatThread, arguments: thread);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          // Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(thread.ownerInitials,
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
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.darkBg, width: 2)),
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
                  child: Text(thread.arena.name,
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
              const SizedBox(height: 3),
              Text(thread.arena.area + ', ' + thread.arena.city,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.darkTextHint)),
              if (last != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  if (last.isMe)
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

class _EmptyInbox extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.chat_bubble_outline_rounded,
            color: AppColors.primary, size: 40),
      ),
      const SizedBox(height: 20),
      const Text('No conversations yet',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary)),
      const SizedBox(height: 6),
      const Text('Chat with arena owners from the arena detail page',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextHint)),
    ]),
  );
}
