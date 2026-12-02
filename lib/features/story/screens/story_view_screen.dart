import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:gapino_chat/features/chat/providers/chat_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/story_model.dart';
import '../models/story_viewer_model.dart';
import '../providers/story_repository.dart';

class StoryViewScreen extends ConsumerStatefulWidget {
  final List<StoryModel> stories; // Stories posted by one user.
  const StoryViewScreen({super.key, required this.stories});

  @override
  ConsumerState<StoryViewScreen> createState() => _StoryViewScreenState();
}

class _StoryViewScreenState extends ConsumerState<StoryViewScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _currentIndex = 0; // Index of the currently visible story.
  bool _isUpdatingLike = false;

  @override
  void initState() {
    super.initState();
    // Set the duration for each story.
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory(); // Advance when the timer completes.
      }
    });

    _startStory();
  }

  void _startStory() {
    _animationController.forward(from: 0.0);
    final story = widget.stories[_currentIndex];
    final currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (currentUserId != null && currentUserId != story.userId) {
      _markStoryViewed(story.id);
    }
  }

  Future<void> _markStoryViewed(String storyId) async {
    try {
      await ref.read(storyRepositoryProvider).viewStory(storyId);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در ثبت بازدید استوری: $error')),
        );
      }
    }
  }

  void _nextStory() {
    if (_currentIndex < widget.stories.length - 1) {
      setState(() => _currentIndex++);
      _startStory();
    } else {
      Navigator.pop(context); // Close the viewer after the last story.
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _startStory();
    }
  }

  Future<void> _toggleLike(StoryModel story) async {
    if (_isUpdatingLike) return;
    setState(() => _isUpdatingLike = true);
    try {
      await ref.read(storyRepositoryProvider).toggleLikeStory(story.id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطا در ثبت لایک: $error')));
      }
    } finally {
      if (mounted) setState(() => _isUpdatingLike = false);
    }
  }

  Future<void> _showViewers(List<StoryViewerModel> viewers) async {
    _animationController.stop();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => StoryViewersSheet(viewers: viewers),
    );
    if (mounted && _animationController.status != AnimationStatus.completed) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final originalStory = widget.stories[_currentIndex];
    final storyAsync = ref.watch(storyStreamProvider(originalStory.id));
    final story = storyAsync.asData?.value ?? originalStory;
    final currentUserId = ref.watch(firebaseAuthProvider).currentUser?.uid;
    final isOwner = currentUserId == story.userId;
    final hasLiked =
        currentUserId != null && story.likes.contains(currentUserId);

    log(story.fontFamily.toString());
    return Scaffold(
      backgroundColor: Color(story.bgColor),
      body: GestureDetector(
        onTapUp: (details) {
          final screenWidth = MediaQuery.of(context).size.width;

          // Tap the right side to advance and the left side to go back.
          if (details.globalPosition.dx > screenWidth * 0.7) {
            _nextStory();
          } else if (details.globalPosition.dx < screenWidth * 0.3) {
            _previousStory();
          }
        },
        onLongPress: () => _animationController
            .stop(), // Pause the timer while the screen is held.
        onLongPressUp: () => _animationController.forward(),
        child: SafeArea(
          child: Stack(
            children: [
              // Story content.
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    story.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontFamily: story.fontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Progress indicators and story header.
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Column(
                  children: [
                    // Story progress indicators.
                    Row(
                      children: widget.stories.asMap().entries.map((entry) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: AnimatedBuilder(
                              animation: _animationController,
                              builder: (context, child) {
                                double value = 0.0;
                                if (entry.key < _currentIndex) {
                                  value = 1.0; // Previous stories are complete.
                                } else if (entry.key == _currentIndex) {
                                  value = _animationController
                                      .value; // Track the current story's progress.
                                }
                                return LinearProgressIndicator(
                                  value: value,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.3,
                                  ),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                  minHeight: 3,
                                  borderRadius: BorderRadius.circular(2),
                                );
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    // User details and close button.
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white30,
                          child: Text(
                            story.userName.isEmpty
                                ? '?'
                                : story.userName.substring(0, 1),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          story.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(LucideIcons.x, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: InkWell(
                                  onTap: isOwner || _isUpdatingLike
                                      ? null
                                      : () => _toggleLike(story),
                                  borderRadius: BorderRadius.circular(24),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (_isUpdatingLike)
                                          const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        else
                                          Icon(
                                            hasLiked ||
                                                    (isOwner &&
                                                        story.likes.isNotEmpty)
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color:
                                                hasLiked ||
                                                    (isOwner &&
                                                        story.likes.isNotEmpty)
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                : Colors.white,
                                            size: 22,
                                          ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${story.likes.length}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (storyAsync.hasError)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'خطا در به‌روزرسانی آمار استوری',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (isOwner)
                        TextButton.icon(
                          onPressed: () => _showViewers(story.viewers),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.black26,
                          ),
                          icon: const Icon(LucideIcons.eye, size: 20),
                          label: Text('${story.viewers.length}'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StoryViewersSheet extends ConsumerWidget {
  const StoryViewersSheet({super.key, required this.viewers});

  final List<StoryViewerModel> viewers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.eye, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      'مشاهده‌کنندگان (${viewers.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (viewers.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      'هنوز کسی این استوری را ندیده است.',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: viewers.length,
                    itemBuilder: (context, index) {
                      final viewer = viewers[index];
                      return _StoryViewerTile(viewer: viewer);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryViewerTile extends ConsumerWidget {
  const _StoryViewerTile({required this.viewer});

  final StoryViewerModel viewer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDataStreamProvider(viewer.userId));
    final time =
        '${viewer.viewedAt.hour.toString().padLeft(2, '0')}:${viewer.viewedAt.minute.toString().padLeft(2, '0')}';

    return userAsync.when(
      data: (user) => ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            user.name.isEmpty ? '?' : user.name.substring(0, 1),
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        title: Text(user.name.isEmpty ? user.username : user.name),
        trailing: Text(time),
      ),
      loading: () => ListTile(
        leading: const CircleAvatar(child: CircularProgressIndicator()),
        title: Text(viewer.userId),
        trailing: Text(time),
      ),
      error: (error, stackTrace) => ListTile(
        leading: const CircleAvatar(child: Icon(LucideIcons.userRound)),
        title: const Text('خطا در دریافت اطلاعات کاربر'),
        trailing: Text(time),
      ),
    );
  }
}
