import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChatMessageInput extends ConsumerStatefulWidget {
  const ChatMessageInput({super.key, required this.receiver});
  final UserModel receiver ;
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ChatMessageInputState();
}

class _ChatMessageInputState extends ConsumerState<ChatMessageInput> {

  final TextEditingController _messageController = TextEditingController();

  Timer? _typingTimer;
  bool _isTyping = false;
   void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    ref
        .read(chatRepositoryProvider)
        .sendMessage(receiverUserData: widget.receiver, text: text);

    _messageController.clear(); // Clear the input after sending the message.
  }
   void _onTextChanged(String text) {
    // Clear the typing status when the input becomes empty.
    if (text.isEmpty) {
      if (_isTyping) {
        setState(() => _isTyping = false);
        ref
            .read(chatRepositoryProvider)
            .setTypingStatus(widget.receiver.uid, false);
      }
      if (_typingTimer?.isActive ?? false) _typingTimer!.cancel();
      return;
    }

    // Set the typing status when the user starts typing.
    if (!_isTyping) {
      setState(() => _isTyping = true);
      ref
          .read(chatRepositoryProvider)
          .setTypingStatus(widget.receiver.uid, true);
    }

  
    if (_typingTimer?.isActive ?? false) _typingTimer!.cancel();


    _typingTimer = Timer(const Duration(seconds: 2), () {
      setState(() => _isTyping = false);
      ref
          .read(chatRepositoryProvider)
          .setTypingStatus(widget.receiver.uid, false);
    });
  }


@override
  void dispose() {
    _messageController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  onChanged: _onTextChanged,
                  decoration: InputDecoration(
                    hintText: 'پیام خود را بنویسید...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  LucideIcons.send,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 18,
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}