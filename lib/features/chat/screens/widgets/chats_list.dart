import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';
import 'package:gapino_chat/core/value/colors.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/chat/models/chat_contact_model.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:gapino_chat/features/chat/screens/chat_screen.dart';
import 'package:gapino_chat/features/chat/screens/widgets/unread_badge.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChatsList extends ConsumerWidget {
  const ChatsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatContactsStream = ref.watch(chatContactsStreamProvider);

    return chatContactsStream.when(
      data: (chatContacts) {
        if (chatContacts.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(top: 40),
            child: Text(
              'هیچ گفتگویی ندارید.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: chatContacts.length,
          itemBuilder: (context, index) {
            final chatContact = chatContacts[index];

         

            return ChatItem(chatContact: chatContact);
          },
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 20),
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => Text('خطا: $error'),
    );
  }
}

class ChatItem extends StatelessWidget {
  const ChatItem({
    super.key,
    required this.chatContact,

  });

  final ChatContactModel chatContact;


  @override
  Widget build(BuildContext context) {
    log(chatContact.profilePic.toString());
    final profileImage = networkImageProvider(chatContact.profilePic);
    final time =
        '${chatContact.timeSent.hour}:${chatContact.timeSent.minute.toString().padLeft(2, '0')}';
    return ListTile(
      onTap: () {
       
        final user = UserModel(
          uid: chatContact.contactId,
          name: chatContact.name,
          profilePic: chatContact.profilePic,
          email: '', // Not needed here.
          username: '', // Not needed here.
          isOnline:
              false, // Use a separate stream for accurate presence; default to false for now.
          lastSeen: DateTime.now(),
        );
    
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(receiver: user),
          ),
        );
      },
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 4,
      ),
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        backgroundImage: profileImage,
        child: profileImage == null ? Text(
          chatContact.name.isEmpty ? '?' : chatContact.name.substring(0, 1),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ) : null,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Show the most recent message time.
          Text(
            time,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          // Show the unread message count.
          UnreadBadge(receiverUserId: chatContact.contactId),
        ],
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            chatContact.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
         
        ],
      ),
      subtitle: Row(
        children: [
          const Icon(
            LucideIcons.checkCheck,
            size: 14,
            color: AppColors.tertiary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              chatContact.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}