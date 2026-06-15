import 'package:get/get.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class ChatController extends GetxController {
  // All threads
  final threads = <MockChatThread>[].obs;

  // The currently open thread (null when on inbox)
  final activeThread = Rxn<MockChatThread>();

  // Messages for the active thread (reactive so we can append)
  final messages = <MockMessage>[].obs;

  // Input field controller via plain string obs (no TextEditingController needed at controller level)
  final inputText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    threads.assignAll(mockChatThreads);
  }

  int get totalUnread =>
      threads.where((t) => t.hasUnread).length;

  void openThread(MockChatThread thread) {
    activeThread.value = thread;
    messages.assignAll(thread.messages);

    // Mark as read
    final idx = threads.indexWhere((t) => t.id == thread.id);
    if (idx != -1 && threads[idx].hasUnread) {
      threads[idx] = MockChatThread(
        id: thread.id,
        arena: thread.arena,
        ownerInitials: thread.ownerInitials,
        messages: thread.messages,
        hasUnread: false,
      );
    }
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final msg = MockMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(),
      isMe: true,
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(msg);

    // Update the thread's last message in the thread list
    if (activeThread.value != null) {
      final idx = threads.indexWhere((t) => t.id == activeThread.value!.id);
      if (idx != -1) {
        final updated = MockChatThread(
          id: activeThread.value!.id,
          arena: activeThread.value!.arena,
          ownerInitials: activeThread.value!.ownerInitials,
          messages: List<MockMessage>.from(messages),
          hasUnread: false,
        );
        threads[idx] = updated;
        activeThread.value = updated;
      }
    }

    // Simulate owner reply after 1.5 s
    Future.delayed(const Duration(milliseconds: 1500), () => _simulateReply());
  }

  void _simulateReply() {
    if (activeThread.value == null) return;

    const replies = [
      'Sure, we can arrange that for you!',
      'Thanks for reaching out. Let me check availability.',
      'Yes, that slot is available. Please proceed with booking.',
      'Our team will get back to you shortly.',
      'Feel free to visit us anytime. We are open 7 days a week.',
    ];

    final reply = MockMessage(
      id: 'm_reply_${DateTime.now().millisecondsSinceEpoch}',
      text: replies[DateTime.now().second % replies.length],
      isMe: false,
      timestamp: DateTime.now(),
      isRead: true,
    );

    messages.add(reply);

    final idx = threads.indexWhere((t) => t.id == activeThread.value!.id);
    if (idx != -1) {
      final updated = MockChatThread(
        id: activeThread.value!.id,
        arena: activeThread.value!.arena,
        ownerInitials: activeThread.value!.ownerInitials,
        messages: List<MockMessage>.from(messages),
        hasUnread: false,
      );
      threads[idx] = updated;
      activeThread.value = updated;
    }
  }

  /// Start a new chat from ArenaDetail screen
  void startChatWithArena(MockArena arena) {
    final existing = threads.firstWhereOrNull((t) => t.arena.id == arena.id);
    if (existing != null) {
      openThread(existing);
    } else {
      final newThread = MockChatThread(
        id: 'c_${arena.id}',
        arena: arena,
        ownerInitials: arena.ownerName
            .split(' ')
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join(),
        messages: [],
        hasUnread: false,
      );
      threads.insert(0, newThread);
      openThread(newThread);
    }
  }
}
