import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
// trimmed imports
import '../../../../core/providers/location_provider.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/permission_service.dart';
import '../providers/sightings_providers.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/create_sighting_response_model.dart';
import '../../data/models/matching_profile_model.dart';

enum MatchingOutcome {
  none,
  matchedStray,
  matchedPet,
  unmatched,
  profileSelection
}

class AddSightingState {
  final XFile? photo;
  final LatLng? location;
  final MatchingOutcome outcome;
  final String? sightingId;
  final List<MatchingProfile> matchingProfiles;

  AddSightingState({
    this.photo,
    this.location,
    this.outcome = MatchingOutcome.none,
    this.sightingId,
    this.matchingProfiles = const [],
  });

  AddSightingState copyWith({
    XFile? photo,
    LatLng? location,
    MatchingOutcome? outcome,
    String? sightingId,
    List<MatchingProfile>? matchingProfiles,
  }) {
    return AddSightingState(
      photo: photo ?? this.photo,
      location: location ?? this.location,
      outcome: outcome ?? this.outcome,
      sightingId: sightingId ?? this.sightingId,
      matchingProfiles: matchingProfiles ?? this.matchingProfiles,
    );
  }
}

class AddSightingNotifier extends AsyncNotifier<AddSightingState> {
  final ImagePicker _picker = ImagePicker();

  @override
  FutureOr<AddSightingState> build() {
    return AddSightingState();
  }

  Future<void> pickImage() async {
    // Request permission for photos before opening gallery
    final ok = await PermissionService.ensurePhotosPermission();
    if (!ok) {
      state = AsyncValue.error(
          Exception('Photos permission denied'), StackTrace.current);
      return;
    }

    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      state = AsyncValue.data(state.value!.copyWith(photo: file));
    }
  }

  Future<void> determineLocation() async {
    state = const AsyncValue.loading();
    try {
      final ok = await PermissionService.ensureLocationPermission();
      if (!ok) {
        state = AsyncValue.error(
            Exception('Location permission denied'), StackTrace.current);
        return;
      }
      // prefer provider-based current location when available
      final latlng = await ref.read(currentLocationProvider.future);
      state = AsyncValue.data(state.value!.copyWith(location: latlng));
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void setLocation(LatLng latLng) {
    state = AsyncValue.data(state.value!.copyWith(location: latLng));
  }

  Future<void> submitSighting() async {
    state = const AsyncValue.loading();
    try {
      final photo = state.value!.photo;
      final loc = state.value!.location;
      if (photo == null || loc == null) {
        throw Exception('Photo and location are required');
      }
      final createUsecase = ref.read(createSightingWithMatchingUsecaseProvider);
      final Either<Failure, CreateSightingResponse> res =
          await createUsecase(photo, loc);
      res.fold((l) => state = AsyncValue.error(l, StackTrace.current), (data) {
        final CreateSightingResponse rsp = data;
        if (rsp.profileSelectionRequired) {
          state = AsyncValue.data(state.value!.copyWith(
            outcome: MatchingOutcome.profileSelection,
            matchingProfiles: rsp.matchingProfiles,
            sightingId: rsp.sightingId,
          ));
        } else {
          state = AsyncValue.data(
              state.value!.copyWith(outcome: MatchingOutcome.matchedPet));
        }
      });

      // We handled API response above and updated state accordingly. No further
      // local usecase call is required for the multipart flow.
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> selectProfileAction(
      {required String action,
      String? profileId,
      Map<String, dynamic>? newProfileData}) async {
    if (state.value?.sightingId == null) return;
    final body = {
      'sighting_id':
          int.tryParse(state.value!.sightingId!) ?? state.value!.sightingId,
      'action': action,
    };
    if (profileId != null)
      body['profile_id'] = int.tryParse(profileId) ?? profileId;
    if (newProfileData != null) body['new_profile_data'] = newProfileData;

    state = const AsyncValue.loading();
    try {
      final usecase = ref.read(selectProfileUsecaseProvider);
      final Either res = await usecase(body);
      res.fold((l) => state = AsyncValue.error(l, StackTrace.current), (r) {
        state = AsyncValue.data(
            state.value!.copyWith(outcome: MatchingOutcome.matchedPet));
      });
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final addSightingNotifierProvider =
    AsyncNotifierProvider<AddSightingNotifier, AddSightingState>(
        AddSightingNotifier.new);
final addSightingProvider = addSightingNotifierProvider;
