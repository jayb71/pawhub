import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../emergency/domain/entities/nearby_resource.dart';

enum ResourceType { vet, shelter, ambulance }

class EmergencyDirectoryNotifier
    extends StateNotifier<AsyncValue<List<NearbyResource>>> {
  EmergencyDirectoryNotifier() : super(const AsyncValue.loading());

  Future<void> fetch(ResourceType type) async {
    state = const AsyncValue.loading();
    await Future.delayed(const Duration(seconds: 1));
    final items = List.generate(
      6,
      (i) => NearbyResource(
          id: 'D$i',
          name: '${type.toString().split('.').last.toUpperCase()} ${i + 1}',
          address: 'Addr ${i + 1}',
          phone: '+10000$i',
          distanceKm: (i + 1) * 0.8),
    );
    state = AsyncValue.data(items);
  }
}

final emergencyDirectoryProvider = StateNotifierProvider<
    EmergencyDirectoryNotifier,
    AsyncValue<List<NearbyResource>>>((ref) => EmergencyDirectoryNotifier());
