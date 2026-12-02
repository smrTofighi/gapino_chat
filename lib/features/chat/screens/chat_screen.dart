import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:gapino_chat/features/chat/screens/widgets/chat_appbar.dart';
import 'package:gapino_chat/features/chat/screens/widgets/chat_message_bubble.dart';
import 'package:gapino_chat/features/chat/screens/widgets/chat_message_input.dart';
import '../../auth/models/user_model.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final UserModel receiver;

  const ChatScreen({super.key, required this.receiver});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChatAppBar(receiver: widget.receiver),
      body: Column(
        children: [
          Expanded(
            child: ref
                .watch(chatStreamProvider(widget.receiver.uid))
                .when(
                  data: (messages) {
                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'اولین پیام را به ${widget.receiver.name} ارسال کنید...',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }
                    // Display the message list.
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        // Check whether the current user sent this message.
                        final isMe =
                            message.senderId ==
                            ref.read(firebaseAuthProvider).currentUser!.uid;

                        if (!isMe && !message.isSeen) {
                          // Wait for the current frame to finish before updating the database.
                          Future.microtask(() {
                            ref
                                .read(chatRepositoryProvider)
                                .setChatMessageSeen(
                                  widget.receiver.uid,
                                  message.messageId,
                                );
                          });
                        }

                        return ChatMessageBubble(isMe: isMe, message: message);
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) =>
                      Center(child: Text('خطا در دریافت پیام‌ها: $error')),
                ),
          ),

          ChatMessageInput(receiver: widget.receiver),
        ],
      ),
    );
  }
}
