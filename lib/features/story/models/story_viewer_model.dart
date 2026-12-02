class StoryViewerModel {
  final String userId; // ID of the user who viewed the story.
  final DateTime viewedAt; // Time the story was viewed.

  StoryViewerModel({
    required this.userId,
    required this.viewedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'viewedAt': viewedAt.millisecondsSinceEpoch,
    };
  }

  factory StoryViewerModel.fromMap(Map<String, dynamic> map) {
    return StoryViewerModel(
      userId: map['userId'] ?? '',
      viewedAt: DateTime.fromMillisecondsSinceEpoch(map['viewedAt']),
    );
  }
}