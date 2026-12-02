import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';
import 'package:gapino_chat/core/value/dimens.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:gapino_chat/features/search/search_screen.dart';
import 'package:gapino_chat/gen/assets.gen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChatsHeader extends ConsumerWidget {
  const ChatsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(firebaseAuthProvider).currentUser?.uid;
    final userAsync = currentUserId != null
        ? ref.watch(userDataStreamProvider(currentUserId))
        : const AsyncValue.loading();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: AppDimens.small,
            children: [
              SizedBox(
                width: 36,
                height: 36,

                child: Image.asset(Assets.icons.logo.path),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'گپینو',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Chats',
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  LucideIcons.search,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onPressed: () {
                  Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SearchScreen()),
          );
                },
              ),
              userAsync.when(
                data: (data) {
                  final profileImage = networkImageProvider(data.profilePic);
                  return Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      image: profileImage == null
                          ? null
                          : DecorationImage(
                              image: profileImage,
                              fit: BoxFit.cover,
                            ),
                    ),
                    alignment: Alignment.center,
                    child: profileImage == null
                        ? Text(
                            data.name.isEmpty ? '?' : data.name.substring(0, 1),
                            style: TextStyle(
                              fontSize: 28,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                        : null,
                  );
                },
                error: (error, stackTrace) => const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
