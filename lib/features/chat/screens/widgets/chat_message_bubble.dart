import 'package:flutter/material.dart';
import 'package:gapino_chat/core/value/colors.dart';
import 'package:gapino_chat/features/chat/models/message_model.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });
  final MessageModel message;
  final bool isMe;
  @override
  Widget build(BuildContext context) {
    final time =
        '${message.timeSent.hour}:${message.timeSent.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        // Keep the message bubble narrower than the full screen.
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomRight: Radius.circular(isMe ? 0 : 16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        // Place the timestamp beside the text or wrap it below when needed.
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          alignment: WrapAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 12,
                bottom: 2,
              ), // Separate the message text from its timestamp.
              child: Text(
                message.text,
                style: TextStyle(
                  color: isMe
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                  fontSize: 14,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min, // Use only the space required.
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: isMe
                        ? Theme.of(
                            context,
                          ).colorScheme.onPrimary.withValues(alpha: 0.7)
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isSeen ? LucideIcons.checkCheck : LucideIcons.check,
                    size: 14,
                    color: message.isSeen ? AppColors.tertiary : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
