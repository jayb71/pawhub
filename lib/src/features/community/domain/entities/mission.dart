class Mission {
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

  Mission({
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
}
