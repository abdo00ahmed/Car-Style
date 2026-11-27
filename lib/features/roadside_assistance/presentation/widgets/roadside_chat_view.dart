import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_chat_message.dart';

class RoadsideChatView extends StatefulWidget {
  const RoadsideChatView({
    super.key,
    required this.messages,
    required this.onSend,
    this.onAttach,
    this.quickReplies = const [],
    this.onQuickReply,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  final List<RoadsideChatMessage> messages;
  final ValueChanged<String> onSend;
  final VoidCallback? onAttach;
  final List<String> quickReplies;
  final ValueChanged<String>? onQuickReply;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  State<RoadsideChatView> createState() => _RoadsideChatViewState();
}

class _RoadsideChatViewState extends State<RoadsideChatView> {
  final _messageController = TextEditingController();

  bool get _isArabic => Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    widget.onSend(message);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null && widget.messages.isEmpty) {
      return _ChatErrorState(
        message: widget.errorMessage!,
        onRetry: widget.onRetry,
        retryLabel: _isArabic ? 'إعادة المحاولة' : 'Try again',
      );
    }

    return Column(
      children: [
        Expanded(
          child: widget.messages.isEmpty
              ? Center(
                  child: Text(
                    _isArabic ? 'لا توجد رسائل بعد' : 'No messages yet',
                    style: TextStyle(
                      color: AppThemeDark.textColor.withValues(alpha: 0.55),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  reverse: true,
                  itemCount: widget.messages.length,
                  itemBuilder: (context, index) {
                    final message =
                        widget.messages[widget.messages.length - 1 - index];
                    return _ChatMessageBubble(message: message);
                  },
                ),
        ),
        if (widget.quickReplies.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              scrollDirection: Axis.horizontal,
              itemCount: widget.quickReplies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final reply = widget.quickReplies[index];
                return ActionChip(
                  label: Text(reply),
                  onPressed: widget.onQuickReply == null
                      ? null
                      : () => widget.onQuickReply!(reply),
                  backgroundColor: AppThemeDark.itemColor,
                  side: BorderSide(
                    color: AppThemeDark.focusAndButtonColor.withValues(
                      alpha: 0.35,
                    ),
                  ),
                  labelStyle: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        _buildComposer(),
      ],
    );
  }

  Widget _buildComposer() {
    final accent = AppThemeDark.focusAndButtonColor;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            if (widget.onAttach != null)
              IconButton(
                onPressed: widget.onAttach,
                tooltip: _isArabic ? 'إرفاق صورة' : 'Attach photo',
                icon: Icon(Icons.add_photo_alternate_outlined, color: accent),
              ),
            Expanded(
              child: TextField(
                controller: _messageController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: _isArabic ? 'اكتب رسالة...' : 'Message...',
                  filled: true,
                  fillColor: AppThemeDark.itemColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _send,
              tooltip: _isArabic ? 'إرسال' : 'Send',
              style: IconButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({required this.message});

  final RoadsideChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.type == RoadsideChatMessageType.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppThemeDark.itemColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: AppThemeDark.textColor.withValues(alpha: 0.65),
                fontSize: 11,
              ),
            ),
          ),
        ),
      );
    }

    final accent = AppThemeDark.focusAndButtonColor;
    final background = message.isMine ? accent : AppThemeDark.itemColor;

    return Align(
      alignment: message.isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isMine ? 16 : 4),
            bottomRight: Radius.circular(message.isMine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.type == RoadsideChatMessageType.photo &&
                message.photoUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  message.photoUrl!,
                  width: 200,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(
                    width: 200,
                    height: 90,
                    child: Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              ),
              if (message.text.isNotEmpty) const SizedBox(height: 8),
            ],
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: TextStyle(
                  color: message.isMine ? Colors.white : AppThemeDark.textColor,
                  fontSize: 13,
                ),
              ),
            if (message.timestamp != null) ...[
              const SizedBox(height: 5),
              Text(
                TimeOfDay.fromDateTime(message.timestamp!).format(context),
                style: TextStyle(
                  color: message.isMine
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppThemeDark.textColor.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatErrorState extends StatelessWidget {
  const _ChatErrorState({
    required this.message,
    required this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textColor = AppThemeDark.textColor;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, color: AppThemeDark.redColor),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: textColor),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onRetry, child: Text(retryLabel)),
            ],
          ],
        ),
      ),
    );
  }
}
