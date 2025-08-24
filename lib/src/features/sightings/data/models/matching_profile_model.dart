class MatchingProfile {
  final int? id;
  final String? name;
  final String? username;
  final String? thumbnailUrl;
  final String? animalName;
  final double? similarityScore;

  MatchingProfile({
    this.id,
    this.name,
    this.username,
    this.thumbnailUrl,
    this.animalName,
    this.similarityScore,
  });

  factory MatchingProfile.fromJson(Map<String, dynamic> json) {
    // The API may return either `id` or `profile_id`, and `animal_name` or `name`.
    final rawId = json['id'] ?? json['profile_id'];
    final id = rawId is int
        ? rawId
        : (rawId != null ? int.tryParse(rawId.toString()) : null);

    double? sim;
    try {
      final s = json['similarity_score'] ?? json['similarity'];
      if (s is num)
        sim = s.toDouble();
      else if (s != null) sim = double.tryParse(s.toString());
    } catch (_) {}

    return MatchingProfile(
      id: id,
      name: json['name']?.toString(),
      username: json['username']?.toString(),
      thumbnailUrl:
          json['thumbnail']?.toString() ?? json['thumbnail_url']?.toString(),
      animalName: json['animal_name']?.toString(),
      similarityScore: sim,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'thumbnail': thumbnailUrl,
        'animal_name': animalName,
        'similarity_score': similarityScore,
      };
}
