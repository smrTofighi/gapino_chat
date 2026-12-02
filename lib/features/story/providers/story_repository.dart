import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/story_model.dart';
import '../models/story_viewer_model.dart';

final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  return StoryRepository(
    firestore: FirebaseFirestore.instance,
    auth: ref.read(firebaseAuthProvider),
  );
});

final storiesStreamProvider = StreamProvider<List<StoryModel>>((ref) {
  return ref.watch(storyRepositoryProvider).getActiveStories();
});

final storyStreamProvider = StreamProvider.family<StoryModel, String>((
  ref,
  storyId,
) {
  return ref.watch(storyRepositoryProvider).getStory(storyId);
});

class StoryRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  StoryRepository({required this.firestore, required this.auth});

  // Create a story with empty engagement lists.
  Future<void> addStory({
    required String userName,
    required String text,
    required int bgColor,
    required String fontFamily,
  }) async {
    try {
      final storyId = firestore.collection('stories').doc().id;
      final story = StoryModel(
        id: storyId,
        userId: auth.currentUser!.uid,
        userName: userName,
        text: text,
        bgColor: bgColor,
        fontFamily: fontFamily,
        createdAt: DateTime.now(),
        likes: [],
        viewers: [],
      );

      await firestore.collection('stories').doc(storyId).set(story.toMap());
    } catch (e) {
      throw Exception('خطا در ثبت استوری: $e');
    }
  }

  // Toggle the current user's like on a story.
  Future<void> toggleLikeStory(String storyId) async {
    final currentUserId = auth.currentUser?.uid;
    if (currentUserId == null) {
      throw StateError('برای لایک کردن باید وارد حساب کاربری شوید.');
    }

    final storyRef = firestore.collection('stories').doc(storyId);

    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(storyRef);
      if (!snapshot.exists) {
        throw StateError('استوری پیدا نشد.');
      }

      final likes = List<String>.from(snapshot.data()?['likes'] ?? []);
      if (likes.contains(currentUserId)) {
        transaction.update(storyRef, {
          'likes': FieldValue.arrayRemove([currentUserId]),
        });
      } else {
        transaction.update(storyRef, {
          'likes': FieldValue.arrayUnion([currentUserId]),
        });
      }
    });
  }

  // Record a story view, excluding the story's author.
  Future<void> viewStory(String storyId) async {
    final currentUserId = auth.currentUser?.uid;
    if (currentUserId == null) {
      throw StateError('برای ثبت بازدید باید وارد حساب کاربری شوید.');
    }

    final storyRef = firestore.collection('stories').doc(storyId);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(storyRef);
      if (!snapshot.exists) {
        throw StateError('استوری پیدا نشد.');
      }

      final storyData = snapshot.data()!;
      if (storyData['userId'] == currentUserId) {
        return;
      }

      final viewers = List<Map<String, dynamic>>.from(
        storyData['viewers'] ?? const [],
      );
      final hasViewed = viewers.any(
        (viewer) => viewer['userId'] == currentUserId,
      );

      if (!hasViewed) {
        final viewer = StoryViewerModel(
          userId: currentUserId,
          viewedAt: DateTime.now(),
        );
        transaction.update(storyRef, {
          'viewers': FieldValue.arrayUnion([viewer.toMap()]),
        });
      }
    });
  }

  // Stream stories created in the last 24 hours.
  Stream<List<StoryModel>> getActiveStories() {
    final yesterday = DateTime.now().subtract(const Duration(hours: 24));
    return firestore
        .collection('stories')
        .where('createdAt', isGreaterThan: yesterday.millisecondsSinceEpoch)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => StoryModel.fromMap(doc.data()))
              .toList();
        });
  }

  Stream<StoryModel> getStory(String storyId) {
    return firestore.collection('stories').doc(storyId).snapshots().map((
      snapshot,
    ) {
      if (!snapshot.exists || snapshot.data() == null) {
        throw StateError('استوری پیدا نشد یا حذف شده است.');
      }
      return StoryModel.fromMap(snapshot.data()!);
    });
  }
}
