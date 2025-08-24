import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/emergency_report.dart';
import '../providers/emergency_providers.dart';
import '../../../../core/providers/location_provider.dart';

class ReportEmergencyNotifier
    extends StateNotifier<AsyncValue<List<EmergencyReport>>> {
  final Ref ref;
  ReportEmergencyNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> submitReport({
    required String type,
    required String description,
    double? lat,
    double? lng,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Determine location if not provided
      double latitude =
          lat ?? ref.read(currentLocationProvider).value!.latitude;
      double longitude =
          lng ?? ref.read(currentLocationProvider).value!.longitude;

      final report = EmergencyReport(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: description,
        latitude: latitude,
        longitude: longitude,
        emergency_type: type,
      );

      final usecase = ref.read(reportEmergencyUsecaseProvider);
      final res = await usecase(report);
      await res.fold((l) => state = AsyncValue.error(l, StackTrace.current),
          (r) async {
        // After reporting, fetch nearby resources from the server.
        final getNearby = ref.read(getNearbyResourcesUsecaseProvider);
        final nearbyRes = await getNearby(latitude, longitude);
        nearbyRes.fold((l) => state = AsyncValue.error(l, StackTrace.current),
            (list) {
          state = AsyncValue.data(list);
        });
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final reportEmergencyProvider = StateNotifierProvider<ReportEmergencyNotifier,
    AsyncValue<List<EmergencyReport>>>((ref) => ReportEmergencyNotifier(ref));
