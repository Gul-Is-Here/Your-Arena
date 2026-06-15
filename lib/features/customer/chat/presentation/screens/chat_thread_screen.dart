import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/customer/chat/presentation/controllers/chat_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key});

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final ChatController _ctrl;
  late final MockChatThread _thread;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<ChatController>();
    _thread = Get.arguments as MockChatThread;
    _ctrl.openThread(_thread);

    // Scroll to bottom after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    // Auto-scroll whenever messages change
    ever(_ctrl.messages, (_) {
      Future.delayed(const Duration(milliseconds: 80), _scrollToBottom);
    });
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _textCtrl.text;
    _textCtrl.clear();
    _ctrl.sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: _buildAppBar(),
      body: Column(children: [
        Expanded(child: _MessageList(ctrl: _ctrl, scrollCtrl: _scrollCtrl)),
        _InputBar(ctrl: _textCtrl, onSend: _send),
      ]),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: AppColors.darkNavBar,
    elevation: 0,
    leading: GestureDetector(
      onTap: Get.back,
      child: const Icon(Icons.arrow_back_rounded, color: AppColors.darkTextPrimary),
    ),
    title: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient, shape: BoxShape.circle),
        child: Center(
          child: Text(_thread.ownerInitials,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_thread.arena.ownerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          Text(_thread.arena.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint)),
        ],
      )),
    ]),
    actions: [
      IconButton(
        icon: const Icon(Icons.call_outlined, color: AppColors.darkTextSecondary),
        onPressed: () {},
      ),
    ],
  );
}

// ── Message list ──────────────────────────────────────────────────────────────

class _MessageList extends StatelessWidget {
  const _MessageList({required this.ctrl, required this.scrollCtrl});
  final ChatController ctrl;
  final ScrollController scrollCtrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final msgs = ctrl.messages;
      if (msgs.isEmpty) {
        return const Center(
          child: Text('Say hi to start the conversation!',
              style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, color: AppColors.darkTextHint)),
        );
      }
      return ListView.builder(
        controller: scrollCtrl,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: msgs.length,
        itemBuilder: (_, i) {
          final prev = i > 0 ? msgs[i - 1] : null;
          final showDateDivider =
              prev == null || !_sameDay(prev.timestamp, msgs[i].timestamp);
          return Column(children: [
            if (showDateDivider) _DateDivider(date: msgs[i].timestamp),
            _Bubble(msg: msgs[i]),
          ]);
        },
      );
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ── Single message bubble ─────────────────────────────────────────────────────

class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});
  final MockMessage msg;

  @override
  Widget build(BuildContext context) {
    final isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72),
        child: Container(
          margin: EdgeInsets.only(
              top: 4, bottom: 4,
              left: isMe ? 40 : 0,
              right: isMe ? 0 : 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: isMe ? AppColors.primaryGradient : null,
            color: isMe ? null : AppColors.darkCard,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
            border: isMe
                ? null
                : Border.all(color: AppColors.darkBorder, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(msg.text,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: isMe
                          ? Colors.white
                          : AppColors.darkTextPrimary,
                      height: 1.4)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_formatTime(msg.timestamp),
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: isMe
                              ? Colors.white.withValues(alpha: 0.7)
                              : AppColors.darkTextHint)),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      msg.isRead
                          ? Icons.done_all_rounded
                          : Icons.done_rounded,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ── Date divider ──────────────────────────────────────────────────────────────

class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.date});
  final DateTime date;

  String _label() {
    final now = DateTime.now();
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${date.day} ${_monthName(date.month)}';
  }

  String _monthName(int m) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(children: [
      const Expanded(child: Divider(color: AppColors.darkBorder)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(_label(),
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.darkTextHint)),
      ),
      const Expanded(child: Divider(color: AppColors.darkBorder)),
    ]),
  );
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatefulWidget {
  const _InputBar({required this.ctrl, required this.onSend});
  final TextEditingController ctrl;
  final VoidCallback onSend;

  @override
  State<_InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<_InputBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(() {
      final v = widget.ctrl.text.isNotEmpty;
      if (v != _hasText) setState(() => _hasText = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, 12 + bottom),
      decoration: const BoxDecoration(
        color: AppColors.darkNavBar,
        border: Border(top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: Row(children: [
        // Text field
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.darkBorder, width: 0.5),
            ),
            child: TextField(
              controller: widget.ctrl,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: AppColors.darkTextPrimary),
              maxLines: 4,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.darkTextHint),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onSubmitted: (_) => widget.onSend(),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Send button
        AnimatedScale(
          scale: _hasText ? 1.0 : 0.8,
          duration: const Duration(milliseconds: 150),
          child: GestureDetector(
            onTap: _hasText ? widget.onSend : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46, height: 46,
              decoration: BoxDecoration(
                gradient: _hasText ? AppColors.primaryGradient : null,
                color: _hasText ? null : AppColors.darkCard,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send_rounded,
                size: 20,
                color: _hasText
                    ? Colors.white
                    : AppColors.darkTextHint,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
