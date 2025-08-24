class CommunityPost {
  final String id;
  final String title;
  final String authorName;
  final String? imageUrl;
  final String description;
  final DateTime timestamp;

  CommunityPost({
    required this.id,
    required this.title,
    required this.authorName,
    this.imageUrl,
    required this.description,
    required this.timestamp,
  });
}
