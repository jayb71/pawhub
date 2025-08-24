import 'dart:async';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pawhub/src/features/emergency/domain/entities/emergency_report.dart';
import 'package:pawhub/src/features/emergency/presentation/providers/emergency_providers.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';
import 'package:pawhub/src/features/sightings/presentation/providers/sightings_providers.dart';

// class SightingMarker {
//   final String id;
//   final String? name;
//   final LatLng location;
//   final String species;
//   final String? breed;
//   final String? type;
//   final String imageUrl;
//   final String reported_by;
//   final DateTime created_at;

//   SightingMarker(
//       {required this.id,
//       this.name,
//       required this.location,
//       required this.species,
//       this.breed,
//       required this.type,
//       required this.imageUrl,
//       required this.created_at,
//       required this.reported_by});
// }

class MapState {
  final List<Sighting> markers;
  final List<EmergencyReport?> emergencies;
  final bool isHeatmapVisible;
  MapState(
      {this.markers = const [],
      this.emergencies = const [],
      this.isHeatmapVisible = false});

  MapState copyWith(
      {List<Sighting>? markers,
      List<EmergencyReport>? emergencies,
      bool? isHeatmapVisible}) {
    return MapState(
        markers: markers ?? this.markers,
        emergencies: emergencies ?? this.emergencies,
        isHeatmapVisible: isHeatmapVisible ?? this.isHeatmapVisible);
  }
}

class MapStateNotifier extends StateNotifier<AsyncValue<MapState>> {
  final Ref ref;

  MapStateNotifier(this.ref) : super(AsyncValue.data(MapState()));

  Future<void> fetchNearbySightings([LatLng? around]) async {
    // call the domain usecase provider
    final usecase = ref.read(getNearbySightingsUsecaseProvider);
    final loc = around ?? LatLng(0, 0);
    final res = await usecase(loc);

    res.fold((failure) {
      // preserve most recent data on failure
      log('Failed to fetch sightings: $failure');
      state = AsyncValue.data(state.value ?? MapState());
    }, (list) {
      final markers = list
          .map((s) => Sighting(
              id: s.id,
              name: s.name,
              location: LatLng(s.location.latitude, s.location.longitude),
              species: s.species,
              breed: s.breed,
              type: s.type,
              imageUrl: s.imageUrl,
              created_at: s.created_at,
              reported_by: s.reported_by))
          .toList();
      // merge with the latest state at write time to avoid races
      final latest = state.value ?? MapState();
      state = AsyncValue.data(MapState(
          markers: markers,
          emergencies: latest.emergencies,
          isHeatmapVisible: latest.isHeatmapVisible));
    });
  }

  Future<void> fetchNearbyEmergencyResources([LatLng? around]) async {
    // call the domain usecase provider
    final usecase = ref.read(getNearbyResourcesUsecaseProvider);
    final loc = around ?? LatLng(0, 0);
    final res = await usecase(loc.latitude, loc.longitude);

    res.fold((failure) {
      log('Failed to fetch emergencies: $failure');
      // preserve most recent data on failure
      state = AsyncValue.data(state.value ?? MapState());
    }, (list) {
      // The usecase returns a list of EmergencyReport entities; use them
      // as the emergencies payload on the map state.
      log('Fetched ${list.length} emergencies: ${list.map((e) => '(${e.latitude},${e.longitude})').toList()}');
      final latest = state.value ?? MapState();
      state = AsyncValue.data(MapState(
          markers: latest.markers,
          emergencies: list,
          isHeatmapVisible: latest.isHeatmapVisible));
    });
  }

  void toggleHeatmap() {
    final current = state.value ?? MapState();
    state = AsyncValue.data(
        current.copyWith(isHeatmapVisible: !current.isHeatmapVisible));
  }
}

final mapStateProvider =
    StateNotifierProvider<MapStateNotifier, AsyncValue<MapState>>(
        (ref) => MapStateNotifier(ref));
