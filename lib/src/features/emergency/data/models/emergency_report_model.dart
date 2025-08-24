import '../../domain/entities/emergency_report.dart';

class EmergencyReportModel {
  final String id;
  final String description;
  final double latitude;
  final double longitude;
  final String? emergency_type;
  final String? createdAt;

  EmergencyReportModel(
      {required this.id,
      required this.description,
      required this.latitude,
      required this.longitude,
      this.emergency_type,
      this.createdAt});

  factory EmergencyReportModel.fromJson(Map<String, dynamic> json) {
    return EmergencyReportModel(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      latitude: (json['latitude'] is num)
          ? (json['latitude'] as num).toDouble()
          : double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: (json['longitude'] is num)
          ? (json['longitude'] as num).toDouble()
          : double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      emergency_type: json['emergency_type']?.toString(),
    );
  }

  /// Parse the server's emergency report object which may include nested
  /// reporter, location, image, emergency_type and created_at fields. We extract a
  /// best-effort id, description and location (latitude/longitude) when present.
  factory EmergencyReportModel.fromServerJson(Map<String, dynamic> json) {
    String id = json['id']?.toString() ?? '';
    String description = json['description']?.toString() ?? '';

    double lat = 0.0;
    double lng = 0.0;

    final location = json['location'];
    if (location is Map<String, dynamic>) {
      if (location['latitude'] is num) {
        lat = (location['latitude'] as num).toDouble();
      } else if (location['lat'] is num) {
        lat = (location['lat'] as num).toDouble();
      }

      if (location['longitude'] is num) {
        lng = (location['longitude'] as num).toDouble();
      } else if (location['lng'] is num) {
        lng = (location['lng'] as num).toDouble();
      }
    }

    // Fallback: some APIs may put coordinates at top-level keys
    if (lat == 0.0 && json['latitude'] is num) {
      lat = (json['latitude'] as num).toDouble();
    }
    if (lng == 0.0 && json['longitude'] is num) {
      lng = (json['longitude'] as num).toDouble();
    }
    final emergency_type = json['emergency_type']?.toString();
    final createdAt =
        json['created_at']?.toString() ?? json['createdAt']?.toString();

    return EmergencyReportModel(
      id: id,
      description: description,
      latitude: lat,
      longitude: lng,
      emergency_type: emergency_type,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'emergency_type': emergency_type,
      };

  EmergencyReport toEntity() => EmergencyReport(
      id: id,
      description: description,
      latitude: latitude,
      longitude: longitude,
      emergency_type: emergency_type,
      createdAt: createdAt);
}
