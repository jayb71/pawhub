import '../../domain/entities/mission.dart';

class MissionModel {
  final int id;
  final String title;
  final String? description;
  final String? missionType;
  final String? missionTypeDisplay;
  final String? city;
  final String? area;
  final double? latitude;
  final double? longitude;
  final String? startDatetime;
  final String? endDatetime;
  final String? contactPhone;
  final String? contactEmail;

  MissionModel({
    required this.id,
    required this.title,
    this.description,
    this.missionType,
    this.missionTypeDisplay,
    this.city,
    this.area,
    this.latitude,
    this.longitude,
    this.startDatetime,
    this.endDatetime,
    this.contactPhone,
    this.contactEmail,
  });

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    double? lat;
    double? lng;
    try {
      final loc = json['location'];
      if (loc is Map) {
        lat = (loc['latitude'] ?? loc['lat']) is num
            ? (loc['latitude'] ?? loc['lat']).toDouble()
            : null;
        lng = (loc['longitude'] ?? loc['lng'] ?? loc['lon']) is num
            ? (loc['longitude'] ?? loc['lng'] ?? loc['lon']).toDouble()
            : null;
      }
    } catch (_) {}

    return MissionModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      missionType: json['mission_type'],
      missionTypeDisplay: json['mission_type_display'],
      city: json['city'],
      area: json['area'],
      latitude: lat,
      longitude: lng,
      startDatetime: json['start_datetime'],
      endDatetime: json['end_datetime'],
      contactPhone: json['contact_phone'],
      contactEmail: json['contact_email'],
    );
  }

  Mission toEntity() => Mission(
        id: id,
        title: title,
        description: description,
        missionType: missionType,
        missionTypeDisplay: missionTypeDisplay,
        city: city,
        area: area,
        latitude: latitude,
        longitude: longitude,
        startDatetime: startDatetime,
        endDatetime: endDatetime,
        contactPhone: contactPhone,
        contactEmail: contactEmail,
      );
}
