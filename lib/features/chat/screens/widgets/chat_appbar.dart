import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';
import 'package:gapino_chat/core/value/colors.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key, required this.receiver});
  final UserModel receiver;
  @override
  PreferredSizeWidget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      leadingWidth: 40,
      leading: IconButton(
        icon: Icon(
          LucideIcons.arrowRight,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      // Load the header details from the database.
      title: ref
          .watch(userDataStreamProvider(receiver.uid))
          .when(
            data: (user) {
              final isTypingAsync = ref.watch(
                typingStatusProvider(receiver.uid),
              );
              final isTyping = isTypingAsync.value ?? false;
              final profileImage = networkImageProvider(user.profilePic);

              // Format the last-seen time.
              final time =
                  '${user.lastSeen.hour}:${user.lastSeen.minute.toString().padLeft(2, '0')}';
              final statusText = user.isOnline
                  ? 'آنلاین'
                  : 'آخرین بازدید $time';

              return Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        backgroundImage: profileImage,
                        child: profileImage == null ? Text(
                          user.name.isEmpty ? '?' : user.name.substring(0, 1),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ) : null,
                      ),
                      if (user.isOnline)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.tertiary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).colorScheme.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        isTyping ? 'در حال نوشتن...' : statusText,
                        style: TextStyle(
                          fontSize: 11,
                          color: isTyping
                              ? Theme.of(context).colorScheme.primary
                              : (user.isOnline
                                    ? AppColors.tertiary
                                    : Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant),
                          fontWeight: isTyping
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => Text(
              receiver.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            error: (error, stack) => const Text('خطا در بارگذاری'),
          ),
      // actions: [
      //   IconButton(
      //     icon: Icon(
      //       LucideIcons.phone,
      //       color: Theme.of(context).colorScheme.primary,
      //       size: 20,
      //     ),
      //     onPressed: () {},
      //   ),
      //   IconButton(
      //     icon: Icon(
      //       LucideIcons.moreVertical,
      //       color: Theme.of(context).colorScheme.onSurfaceVariant,
      //       size: 20,
      //     ),
      //     onPressed: () {},
      //   ),
      // ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);


}
