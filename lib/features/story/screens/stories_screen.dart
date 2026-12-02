import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/story_repository.dart';
import '../models/story_model.dart';
import 'add_story_screen.dart';
import 'story_view_screen.dart';

class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  // User ID of the story group currently showing its loading animation.
  String? _loadingUserId;

  @override
  Widget build(BuildContext context) {
    final storiesStream = ref.watch(storiesStreamProvider);
    final currentUserId = ref.watch(firebaseAuthProvider).currentUser?.uid;
    final currentUserAsync = currentUserId != null ? ref.watch(userDataStreamProvider(currentUserId)) : const AsyncValue.loading();

    return Scaffold(
      appBar: AppBar(
        title: const Text('استوری‌ها', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), centerTitle: true, elevation: 0,
      ),
      body: storiesStream.when(
        data: (stories) {
          if (stories.isEmpty) return Center(child: Text('هیچ استوری جدیدی وجود ندارد.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)));

          // 1. Sort stories from oldest to newest for playback.
          final allStories = List<StoryModel>.from(stories);
          allStories.sort((a, b) => a.createdAt.compareTo(b.createdAt));

          // 2. Group stories by user.
          final Map<String, List<StoryModel>> userStoriesMap = {};
          for (var story in allStories) {
            if (!userStoriesMap.containsKey(story.userId)) userStoriesMap[story.userId] = [];
            userStoriesMap[story.userId]!.add(story);
          }

          // 3. Show the current user's stories first, then unseen stories, then viewed stories.
          final groupedStories = userStoriesMap.values.toList();
          groupedStories.sort((groupA, groupB) {
            final isAMy = groupA.first.userId == currentUserId;
            final isBMy = groupB.first.userId == currentUserId;
            
            final hasAUnseen = groupA.any((s) => !s.viewers.any((v) => v.userId == currentUserId));
            final hasBUnseen = groupB.any((s) => !s.viewers.any((v) => v.userId == currentUserId));

            if (isAMy && !isBMy) return -1;
            if (!isAMy && isBMy) return 1;
            if (hasAUnseen && !hasBUnseen) return -1;
            if (!hasAUnseen && hasBUnseen) return 1;

            return groupB.last.createdAt.compareTo(groupA.last.createdAt);
          });

          // 4. Render the story list.
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: groupedStories.length,
            itemBuilder: (context, index) {
              final userGroup = groupedStories[index];
              final isMyStory = userGroup.first.userId == currentUserId;
              // Highlight the ring if at least one story in this group is unseen.
              final hasUnseen = userGroup.any((s) => !s.viewers.any((v) => v.userId == currentUserId));

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                onTap: () async {
                  // Start the loading animation.
                  setState(() => _loadingUserId = userGroup.first.userId);
                  
                  // Add a short delay before opening the story.
                  await Future.delayed(const Duration(milliseconds: 600));
                  if (!mounted) return;
                  
                  // Stop the animation and open the full-screen viewer.
                  setState(() => _loadingUserId = null);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => StoryViewScreen(stories: userGroup)));
                },
                leading: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Show the colored or gray ring around the profile.
                    Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: isMyStory ? Colors.grey.shade300 : (hasUnseen ? Theme.of(context).colorScheme.primary : Colors.grey.shade300), width: 2),
                      ),
                    ),
                    // Show a loading indicator while opening the story.
                    if (_loadingUserId == userGroup.first.userId)
                      SizedBox(
                        width: 54, height: 54,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                      ),
                    // User avatar.
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      child: Text(userGroup.first.userName.substring(0, 1), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                title: Text(isMyStory ? 'استوری من' : userGroup.first.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                subtitle: Text(
                  '${userGroup.length} استوری • ${userGroup.last.createdAt.hour}:${userGroup.last.createdAt.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('خطا: $e')),
      ),
      floatingActionButton: currentUserAsync.when(
        data: (user) => FloatingActionButton(
          backgroundColor: Theme.of(context).colorScheme.primary,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddStoryScreen(currentUser: user))),
          child: Icon(
            LucideIcons.camera,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        loading: () => const FloatingActionButton(onPressed: null, backgroundColor: Colors.grey, child: CircularProgressIndicator(color: Colors.white)),
        error: (e, st) => const SizedBox.shrink(),
      ),
    );
  }
}