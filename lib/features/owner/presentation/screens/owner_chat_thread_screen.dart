import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_chat_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart';

/// Owner's view of a chat thread.
///
/// Perspective convention (same model, flipped display):
///   msg.isMe == true  → customer sent → LEFT bubble (grey)
///   msg.isMe == false → owner sent   → RIGHT bubble (green gradient)
class OwnerChatThreadScreen extends StatefulWidget {
  const OwnerChatThreadScreen({super.key});

  @override
  State<OwnerChatThreadScreen> createState() => _OwnerChatThreadScreenState();
}

class _OwnerChatThreadScreenState extends State<OwnerChatThreadScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final OwnerChatController _ctrl;
  late final MockChatThread _thread;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<OwnerChatController>();
    _thread = Get.arguments as MockChatThread;
    _ctrl.openThread(_thread);

    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom());

    ever(_ctrl.messages,
        (_) => Future.delayed(const Duration(milliseconds: 80), _scrollToBottom));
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.darkBg,
    appBar: _buildAppBar(),
    body: Column(children: [
      // Arena context banner
      Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.06),
          border: const Border(
              bottom: BorderSide(
                  color: AppColors.darkBorder, width: 0.5)),
        ),
        child: Row(children: [
          const Icon(Icons.stadium_rounded,
              size: 13, color: AppColors.accent),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${_thread.arena.name} · ${_thread.arena.area}, ${_thread.arena.city}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.accent),
            ),
          ),
        ]),
      ),

      Expanded(
          child: _OwnerMessageList(
              ctrl: _ctrl, scrollCtrl: _scrollCtrl)),
      _InputBar(ctrl: _textCtrl, onSend: _send),
    ]),
  );

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: AppColors.darkNavBar,
    elevation: 0,
    leading: GestureDetector(
      onTap: Get.back,
      child: const Icon(Icons.arrow_back_rounded,
          color: AppColors.darkTextPrimary),
    ),
    title: Row(children: [
      // Customer avatar
      Container(
        width: 36, height: 36,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(_thread.customerInitials,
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
          Text(_thread.customerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          const Text('Customer',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint)),
        ],
      )),
    ]),
    actions: [
      IconButton(
        icon: const Icon(Icons.call_outlined,
            color: AppColors.darkTextSecondary),
        onPressed: () {},
      ),
    ],
  );
}

// ── Message list (owner's perspective) ───────────────────────────────────────

class _OwnerMessageList extends StatelessWidget {
  const _OwnerMessageList(
      {required this.ctrl, required this.scrollCtrl});
  final OwnerChatController ctrl;
  final ScrollController scrollCtrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final msgs = ctrl.messages;
      if (msgs.isEmpty) {
        return const Center(
          child: Text('No messages yet. Say hello!',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.darkTextHint)),
        );
      }
      return ListView.builder(
        controller: scrollCtrl,
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: msgs.length,
        itemBuilder: (_, i) {
          final prev = i > 0 ? msgs[i - 1] : null;
          final showDateDivider = prev == null ||
              !_sameDay(prev.timestamp, msgs[i].timestamp);
          return Column(children: [
            if (showDateDivider)
              _DateDivider(date: msgs[i].timestamp),
            _OwnerBubble(msg: msgs[i]),
          ]);
        },
      );
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ── Bubble — owner's perspective (isMe flipped) ───────────────────────────────

class _OwnerBubble extends StatelessWidget {
  const _OwnerBubble({required this.msg});
  final MockMessage msg;

  @override
  Widget build(BuildContext context) {
    // Flip: owner's messages (isMe == false) appear on the RIGHT
    final isOwnerMessage = !msg.isMe;

    return Align(
      alignment: isOwnerMessage
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72),
        child: Container(
          margin: EdgeInsets.only(
              top: 4,
              bottom: 4,
              left: isOwnerMessage ? 40 : 0,
              right: isOwnerMessage ? 0 : 40),
          padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            // Owner bubbles: accent green gradient; customer: dark card
            gradient: isOwnerMessage
                ? const LinearGradient(
                    colors: [AppColors.accent, Color(0xFF00A87A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isOwnerMessage ? null : AppColors.darkCard,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft:
                  Radius.circular(isOwnerMessage ? 16 : 4),
              bottomRight:
                  Radius.circular(isOwnerMessage ? 4 : 16),
            ),
            border: isOwnerMessage
                ? null
                : Border.all(
                    color: AppColors.darkBorder, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: isOwnerMessage
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(msg.text,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: isOwnerMessage
                          ? Colors.white
                          : AppColors.darkTextPrimary,
                      height: 1.4)),
              const SizedBox(height: 4),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_formatTime(msg.timestamp),
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: isOwnerMessage
                            ? Colors.white.withValues(alpha: 0.7)
                            : AppColors.darkTextHint)),
                if (isOwnerMessage) ...[
                  const SizedBox(width: 4),
                  Icon(
                    msg.isRead
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ],
              ]),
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

// ── Date divider ─────────────────────────────────────────────────────────────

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
        border: Border(
            top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
      ),
      child: Row(children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(24),
              border:
                  Border.all(color: AppColors.darkBorder, width: 0.5),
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
                hintText: 'Reply to customer...',
                hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.darkTextHint),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(vertical: 8),
              ),
              onSubmitted: (_) => widget.onSend(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedScale(
          scale: _hasText ? 1.0 : 0.8,
          duration: const Duration(milliseconds: 150),
          child: GestureDetector(
            onTap: _hasText ? widget.onSend : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46, height: 46,
              decoration: BoxDecoration(
                gradient:
                    _hasText ? AppColors.accentGradient : null,
                color: _hasText ? null : AppColors.darkCard,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.send_rounded,
                  size: 20,
                  color: _hasText
                      ? Colors.white
                      : AppColors.darkTextHint),
            ),
          ),
        ),
      ]),
    );
  }
}
