import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/nearby_resource.dart';
import '../../domain/entities/emergency_report.dart';

class ReportEmergencyNotifier extends AsyncNotifier<List<NearbyResource>> {
  @override
  FutureOr<List<NearbyResource>> build() async {
    // start with an empty list
    return [];
  }

  /// Submit an emergency report and (simulated) return a list of nearby resources
  Future<void> submitReport(EmergencyReport report) async {
    state = const AsyncValue.loading();
    try {
      // In a real app, call repository/usecase to submit and fetch nearby resources.
      final resources = List.generate(
        5,
        (i) => NearbyResource(
          id: 'R$i',
          name: 'Resource ${i + 1}',
          address: '123 Main St, City',
          phone: '+1234567${i}0',
          distanceKm: (i + 1) * 0.5,
        ),
      );

      state = AsyncValue.data(resources);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final reportEmergencyNotifierProvider =
    AsyncNotifierProvider<ReportEmergencyNotifier, List<NearbyResource>>(
        ReportEmergencyNotifier.new);
final reportEmergencyProvider = reportEmergencyNotifierProvider;
