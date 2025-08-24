import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class DriveKpis {
  final int animalsCovered;
  final int sterilized;
  final double areaCoveragePercent;

  DriveKpis(
      {required this.animalsCovered,
      required this.sterilized,
      required this.areaCoveragePercent});
}

class DriveActivity {
  final String id;
  final String description;
  final DateTime timestamp;
  final LatLng location;

  DriveActivity(
      {required this.id,
      required this.description,
      required this.timestamp,
      required this.location});
}

class Volunteer {
  final String id;
  final String name;
  final String? avatarUrl;

  Volunteer({required this.id, required this.name, this.avatarUrl});
}

class MissionDashboardNotifier
    extends FamilyAsyncNotifier<Map<String, dynamic>, String> {
  @override
  FutureOr<Map<String, dynamic>> build(String driveId) async {
    // Return a small map with KPIs, activities and volunteers
    final kpis = DriveKpis(
        animalsCovered: 120, sterilized: 45, areaCoveragePercent: 62.5);
    final activities = List.generate(
        8,
        (i) => DriveActivity(
            id: 'a$i',
            description: 'Sighting ${i + 1}',
            timestamp: DateTime.now().subtract(Duration(minutes: i * 5)),
            location: LatLng(12.97 + i * 0.001, 77.59 + i * 0.001)));
    final volunteers = List.generate(
        6, (i) => Volunteer(id: 'v$i', name: 'Volunteer ${i + 1}'));
    return {'kpis': kpis, 'activities': activities, 'volunteers': volunteers};
  }

  Future<void> refresh(String driveId) async {
    state = const AsyncValue.loading();
    try {
      final data = await build(driveId);
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final missionDashboardNotifierProvider = AsyncNotifierProvider.family<
    MissionDashboardNotifier,
    Map<String, dynamic>,
    String>(MissionDashboardNotifier.new);
final missionDashboardProvider = missionDashboardNotifierProvider;
