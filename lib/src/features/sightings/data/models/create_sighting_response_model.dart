import 'matching_profile_model.dart';

class CreateSightingResponse {
  final String? sightingId;
  final bool profileSelectionRequired;
  final List<MatchingProfile> matchingProfiles;

  CreateSightingResponse(
      {this.sightingId,
      this.profileSelectionRequired = false,
      this.matchingProfiles = const []});

  factory CreateSightingResponse.fromJson(Map<String, dynamic> json) {
    final sighting = json['sighting'];
    final sightingId = sighting != null ? (sighting['id']?.toString()) : null;

    final profilesRaw = json['matching_profiles'] as List?;
    final profiles = profilesRaw != null
        ? profilesRaw
            .map((e) =>
                MatchingProfile.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <MatchingProfile>[];

    // Sort by similarity score descending when available
    profiles.sort((a, b) {
      final sa = a.similarityScore ?? 0.0;
      final sb = b.similarityScore ?? 0.0;
      return sb.compareTo(sa);
    });

    return CreateSightingResponse(
      sightingId: sightingId,
      profileSelectionRequired: json['profile_selection_required'] == true,
      matchingProfiles: profiles,
    );
  }

  Map<String, dynamic> toJson() => {
        'sighting': {'id': sightingId},
        'profile_selection_required': profileSelectionRequired,
        'matching_profiles': matchingProfiles.map((e) => e.toJson()).toList(),
      };
}
