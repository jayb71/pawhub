import 'package:latlong2/latlong.dart';

class Sighting {
  final String id;
  final String? name;
  final LatLng location;
  final String species;
  final String? breed;
  final String? type;
  final String imageUrl;
  final String reported_by;
  final DateTime created_at;

  const Sighting(
      {required this.id,
      this.name,
      required this.location,
      required this.species,
      this.breed,
      required this.type,
      required this.imageUrl,
      required this.created_at,
      required this.reported_by});

  factory Sighting.fromJson(Map<String, dynamic> json) {
    return Sighting(
      id: json['id']?.toString() ?? '',
      name: json['animal']?['name']?.toString(),
      location: LatLng(
        (json['location']?['latitude'] is num)
            ? (json['location']?['latitude'] as num).toDouble()
            : double.tryParse(
                    json['location']?['latitude']?.toString() ?? '') ??
                0.0,
        (json['location']?['longitude'] is num)
            ? (json['location']?['longitude'] as num).toDouble()
            : double.tryParse(
                    json['location']?['longitude']?.toString() ?? '') ??
                0.0,
      ),
      species: json['animal']?['species']?.toString() ?? '',
      breed: json['animal']?['breed']?.toString(),
      type: json['animal']?['type']?.toString(),
      imageUrl: (json['image']?['image_url'] ??
                  json['image']?['imageUrl'] ??
                  json['image']?['url'])
              ?.toString() ??
          '',
      reported_by: (json['reporter']?['name'] ?? json['reporter']?['username'])
              ?.toString() ??
          '',
      created_at: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': {
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
        'species': species,
        'breed': breed,
        'type': type,
        'imageUrl': imageUrl,
        'reported_by': reported_by,
        'created_at': created_at.toIso8601String(),
      };

  Sighting toEntity() => Sighting(
        id: id,
        name: name,
        location: location,
        species: species,
        breed: breed,
        type: type,
        imageUrl: imageUrl,
        created_at: created_at,
        reported_by: reported_by,
      );

  @override
  String toString() =>
      'Sighting(id: $id, name: $name, location: $location, species: $species, breed: $breed, type: $type, imageUrl: $imageUrl, created_at: $created_at, reported_by: $reported_by)';
}
