import '../../domain/entities/nearby_resource.dart';

class NearbyResourceModel {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double distanceKm;

  NearbyResourceModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.distanceKm,
  });

  factory NearbyResourceModel.fromJson(Map<String, dynamic> json) {
    return NearbyResourceModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      distanceKm: (json['distance_km'] is num)
          ? (json['distance_km'] as num).toDouble()
          : double.tryParse(json['distance_km']?.toString() ?? '') ?? 0.0,
    );
  }

  NearbyResource toEntity() => NearbyResource(
        id: id,
        name: name,
        address: address,
        phone: phone,
        distanceKm: distanceKm,
      );
}
