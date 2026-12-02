
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';

class UnreadBadge extends ConsumerWidget {
  final String receiverUserId;

  const UnreadBadge({super.key, required this.receiverUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen for this user's unread message count.
    final unreadCountAsync = ref.watch(unreadMessagesProvider(receiverUserId));

    return unreadCountAsync.when(
      data: (count) {
        // Hide the badge when there are no unread messages.
        if (count == 0) return const SizedBox.shrink();

        // Render a red circular badge.
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Colors.redAccent,
            shape: BoxShape.circle,
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
