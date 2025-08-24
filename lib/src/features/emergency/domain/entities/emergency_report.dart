class EmergencyReport {
  final String id;
  final String description;
  final double latitude;
  final double longitude;
  final String? createdAt;
  final String? emergency_type;

  const EmergencyReport({
    required this.id,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.createdAt,
    this.emergency_type,
  });

  @override
  String toString() =>
      'EmergencyReport(id: $id, description: $description, emergency_type: $emergency_type)';
}
