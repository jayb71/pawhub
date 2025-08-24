import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/services/location_service.dart';

enum MatchingOutcome { none, matchedStray, matchedPet, unmatched }

class AddSightingState {
  final List<XFile> photos;
  final LatLng? location;
  final String? speciesGuess;
  final Set<String> selectedTags;
  final MatchingOutcome outcome;

  AddSightingState({
    List<XFile>? photos,
    this.location,
    this.speciesGuess,
    Set<String>? selectedTags,
    this.outcome = MatchingOutcome.none,
  })  : photos = photos ?? [],
        selectedTags = selectedTags ?? {};

  AddSightingState copyWith({
    List<XFile>? photos,
    LatLng? location,
    String? speciesGuess,
    Set<String>? selectedTags,
    MatchingOutcome? outcome,
  }) {
    return AddSightingState(
      photos: photos ?? this.photos,
      location: location ?? this.location,
      speciesGuess: speciesGuess ?? this.speciesGuess,
      selectedTags: selectedTags ?? this.selectedTags,
      outcome: outcome ?? this.outcome,
    );
  }
}

class AddSightingNotifier extends StateNotifier<AsyncValue<AddSightingState>> {
  final ImagePicker _picker = ImagePicker();
  AddSightingNotifier() : super(AsyncValue.data(AddSightingState()));

  Future<void> pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        final current = state.value!;
        state = AsyncValue.data(
            current.copyWith(photos: List.from(current.photos)..add(file)));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> determineLocation() async {
    state = const AsyncValue.loading();
    try {
      final pos = await LocationService.getCurrentPosition();
      final latlng = LatLng(pos.latitude, pos.longitude);
      final current = state.value ?? AddSightingState();
      state = AsyncValue.data(current.copyWith(location: latlng));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void toggleTag(String tag) {
    final current = state.value ?? AddSightingState();
    final tags = Set<String>.from(current.selectedTags);
    if (tags.contains(tag))
      tags.remove(tag);
    else
      tags.add(tag);
    state = AsyncValue.data(current.copyWith(selectedTags: tags));
  }

  void setLocation(LatLng? location) {
    final current = state.value ?? AddSightingState();
    state = AsyncValue.data(current.copyWith(location: location));
  }

  void setSpeciesGuess(String guess) {
    final current = state.value ?? AddSightingState();
    state = AsyncValue.data(current.copyWith(speciesGuess: guess));
  }

  Future<void> submitSighting() async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(seconds: 2));
      final current = state.value ?? AddSightingState();
      final hasName = (current.speciesGuess ?? '').isNotEmpty;
      final outcome =
          hasName ? MatchingOutcome.matchedPet : MatchingOutcome.unmatched;
      state = AsyncValue.data(current.copyWith(outcome: outcome));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final addSightingProvider =
    StateNotifierProvider<AddSightingNotifier, AsyncValue<AddSightingState>>(
  (ref) => AddSightingNotifier(),
);
