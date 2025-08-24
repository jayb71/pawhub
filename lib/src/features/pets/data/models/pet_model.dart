class Pet {
  final int id;
  final String name;
  final String species;
  final String breed;
  final bool isSterilized;
  final List<String> images;
  final double? latitude;
  final double? longitude;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.isSterilized,
    required this.images,
    this.latitude,
    this.longitude,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    final imgs = (json['images'] as List?)
            ?.map((e) => (e as Map)['image_url'] as String? ?? '')
            .where((s) => s.isNotEmpty)
            .toList() ??
        [];
    double? lat;
    double? lng;
    try {
      final loc = json['location'];
      if (loc is Map) {
        lat = (loc['latitude'] ?? loc['lat']) is num
            ? (loc['latitude'] ?? loc['lat']).toDouble()
            : null;
        lng = (loc['longitude'] ?? loc['lng']) is num
            ? (loc['longitude'] ?? loc['lng']).toDouble()
            : null;
      }
    } catch (_) {}

    return Pet(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      species: json['species'] ?? '',
      breed: json['breed'] ?? '',
      isSterilized: json['is_sterilized'] == true,
      images: imgs,
      latitude: lat,
      longitude: lng,
    );
  }
}
