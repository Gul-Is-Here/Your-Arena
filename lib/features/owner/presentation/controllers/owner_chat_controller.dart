import 'package:get/get.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

/// Manages the owner-side chat.
///
/// Perspective convention (same as customer side):
///   [MockMessage.isMe == true]  → sent by the CUSTOMER
///   [MockMessage.isMe == false] → sent by the OWNER
///
/// The thread screen flips the bubble alignment: owner messages go on the
/// RIGHT (isMe == false), customer messages go on the LEFT (isMe == true).
class OwnerChatController extends GetxController {
  // All chat threads that belong to this owner's arenas
  final threads = <MockChatThread>[].obs;

  // The currently open thread (null when on inbox)
  final activeThread = Rxn<MockChatThread>();

  // Messages for the active thread
  final messages = <MockMessage>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadThreads();
  }

  void _loadThreads() {
    final ownerArenaIds = currentOwner.arenas.map((a) => a.id).toSet();
    final ownerThreads = mockChatThreads
        .where((t) => ownerArenaIds.contains(t.arena.id))
        .toList();
    threads.assignAll(ownerThreads);
  }

  /// Number of threads with unread customer messages
  int get unreadCount => threads.where((t) => t.hasUnread).length;

  void openThread(MockChatThread thread) {
    activeThread.value = thread;
    messages.assignAll(thread.messages);

    // Mark as read from owner's perspective
    final idx = threads.indexWhere((t) => t.id == thread.id);
    if (idx != -1 && threads[idx].hasUnread) {
      threads[idx] = _copyThread(threads[idx], hasUnread: false);
    }
  }

  /// Owner sends a message → isMe: false (customer perspective: "not from me")
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final msg = MockMessage(
      id: 'om_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(),
      isMe: false, // ← owner sent this (isMe is from customer's POV)
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(msg);
    _syncActiveThread();

    // Simulate customer reply after 2 s
    Future.delayed(const Duration(seconds: 2), _simulateCustomerReply);
  }

  void _simulateCustomerReply() {
    if (activeThread.value == null) return;

    const replies = [
      'Thanks for the quick reply!',
      'That sounds great, I will proceed with the booking.',
      'Perfect, see you then!',
      'Can I get a discount for a group of 10+?',
      'Is parking available on weekends?',
    ];

    final reply = MockMessage(
      id: 'cm_reply_${DateTime.now().millisecondsSinceEpoch}',
      text: replies[DateTime.now().second % replies.length],
      isMe: true, // ← customer replied (isMe == true from customer's POV)
      timestamp: DateTime.now(),
      isRead: true,
    );

    messages.add(reply);
    _syncActiveThread();
  }

  void _syncActiveThread() {
    if (activeThread.value == null) return;
    final idx = threads.indexWhere((t) => t.id == activeThread.value!.id);
    if (idx == -1) return;

    final updated = _copyThread(
      activeThread.value!,
      messages: List<MockMessage>.from(messages),
      hasUnread: false,
    );
    threads[idx] = updated;
    activeThread.value = updated;
  }

  MockChatThread _copyThread(
    MockChatThread src, {
    List<MockMessage>? messages,
    bool? hasUnread,
  }) =>
      MockChatThread(
        id: src.id,
        arena: src.arena,
        ownerInitials: src.ownerInitials,
        customerName: src.customerName,
        customerInitials: src.customerInitials,
        messages: messages ?? src.messages,
        hasUnread: hasUnread ?? src.hasUnread,
      );
}
