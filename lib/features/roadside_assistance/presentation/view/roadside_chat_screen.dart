import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_chat_message.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_chat_view.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_page_shell.dart';

class RoadsideChatScreen extends StatefulWidget {
  const RoadsideChatScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.initialMessages = const [],
    this.quickReplies = const [],
  });

  final String title;
  final String? subtitle;
  final List<RoadsideChatMessage> initialMessages;
  final List<String> quickReplies;

  @override
  State<RoadsideChatScreen> createState() => _RoadsideChatScreenState();
}

class _RoadsideChatScreenState extends State<RoadsideChatScreen> {
  late final List<RoadsideChatMessage> _messages = [...widget.initialMessages];

  @override
  Widget build(BuildContext context) {
    return RoadsidePageShell(
      title: widget.title,
      subtitle: widget.subtitle,
      showBackButton: true,
      body: RoadsideChatView(
        messages: _messages,
        quickReplies: widget.quickReplies,
        onQuickReply: _addMessage,
        onSend: _addMessage,
        onAttach: () {
          final isArabic = Directionality.of(context) == TextDirection.rtl;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'سيتم إرفاق الصور عند ربط التخزين'
                    : 'Photo upload will be available when storage is connected',
              ),
            ),
          );
        },
      ),
    );
  }

  void _addMessage(String text) {
    setState(() {
      _messages.add(
        RoadsideChatMessage(
          text: text,
          isMine: true,
          timestamp: DateTime.now(),
        ),
      );
    });
  }
}

List<RoadsideChatMessage> roadsideDemoChat({
  required String sender,
  required String greeting,
}) => [
  RoadsideChatMessage(
    text: greeting,
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
  ),
  RoadsideChatMessage(
    text: 'Thanks, I will keep you updated.',
    isMine: true,
    timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
  ),
  RoadsideChatMessage(
    text: sender,
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
  ),
];

Color roadsideStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'finished':
      return AppThemeDark.greenColor;
    case 'cancelled':
      return AppThemeDark.redColor;
    case 'new':
      return const Color(0xFFFFA52F);
    default:
      return AppThemeDark.focusAndButtonColor;
  }
}
