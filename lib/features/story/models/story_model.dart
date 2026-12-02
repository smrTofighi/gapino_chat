import 'story_viewer_model.dart';

class StoryModel {
  final String id;
  final String userId; // ID of the story's author.
  final String userName; // Name of the story's author.
  final String text; // Story text.
  final int bgColor; // Background color.
  final String fontFamily; // Font family.
  final DateTime createdAt; // Creation time, used for the 24-hour expiry.
  
  // Engagement data for this story.
  final List<String> likes; // IDs of users who liked the story.
  final List<StoryViewerModel> viewers; // Viewers and their view times.

  StoryModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.text,
    required this.bgColor,
    required this.fontFamily,
    required this.createdAt,
    required this.likes,
    required this.viewers,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'text': text,
      'bgColor': bgColor,
      'fontFamily': fontFamily,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'likes': likes,
      'viewers': viewers.map((x) => x.toMap()).toList(),
    };
  }

  factory StoryModel.fromMap(Map<String, dynamic> map) {
    return StoryModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      text: map['text'] ?? '',
      bgColor: map['bgColor'] ?? 0xFF000000,
      fontFamily: map['fontFamily'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      // Read the list of likes.
      likes: List<String>.from(map['likes'] ?? []),
      // Read and parse the viewer list.
      viewers: map['viewers'] != null
          ? List<StoryViewerModel>.from(
              map['viewers']?.map((x) => StoryViewerModel.fromMap(x)))
          : [],
    );
  }
}