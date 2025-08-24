import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/adoptable_pet.dart';

class AdoptionGalleryState {
  final List<AdoptablePet> pets;
  final Map<String, String> activeFilters;

  AdoptionGalleryState({required this.pets, Map<String, String>? activeFilters})
      : activeFilters = activeFilters ?? {};

  AdoptionGalleryState copyWith(
      {List<AdoptablePet>? pets, Map<String, String>? activeFilters}) {
    return AdoptionGalleryState(
        pets: pets ?? this.pets,
        activeFilters: activeFilters ?? this.activeFilters);
  }
}

class AdoptionGalleryNotifier extends AsyncNotifier<AdoptionGalleryState> {
  @override
  FutureOr<AdoptionGalleryState> build() async {
    // initial load
    final pets = await _loadPets();
    return AdoptionGalleryState(pets: pets);
  }

  Future<List<AdoptablePet>> _loadPets({Map<String, String>? filters}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // fake data for now
    final list = List.generate(
      8,
      (i) => AdoptablePet(
        id: 'P$i',
        name: 'Buddy ${i + 1}',
        age: (i % 7) + 1,
        sex: i % 2 == 0 ? 'Male' : 'Female',
        breed: i % 2 == 0 ? 'Mixed' : 'Tabby',
        imageUrl: 'https://picsum.photos/id/${100 + i}/400/400',
        vaccinated: i % 2 == 0,
        sterilized: i % 3 == 0,
        description: 'Friendly and playful. Great with families.',
      ),
    );

    if (filters == null || filters.isEmpty) return list;

    // simple filter handling
    var filtered = list;
    if (filters.containsKey('type')) {
      final v = filters['type']!.toLowerCase();
      filtered = filtered
          .where((p) => (v == 'dogs'
              ? p.breed.toLowerCase().contains('mix') ||
                  p.breed.toLowerCase().contains('dog')
              : p.breed.toLowerCase().contains('tabby') ||
                  p.breed.toLowerCase().contains('cat')))
          .toList();
    }

    return filtered;
  }

  Future<void> fetchPets() async {
    state = const AsyncValue.loading();
    try {
      final res = await _loadPets(filters: state.value?.activeFilters);
      state = AsyncValue.data(AdoptionGalleryState(
          pets: res, activeFilters: state.value?.activeFilters ?? {}));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> applyFilter(String key, String value) async {
    final current = state.value ?? AdoptionGalleryState(pets: []);
    final newFilters = Map<String, String>.from(current.activeFilters)
      ..[key] = value;
    state = AsyncValue.data(current.copyWith(activeFilters: newFilters));
    await fetchPets();
  }
}

final adoptionGalleryProvider =
    AsyncNotifierProvider<AdoptionGalleryNotifier, AdoptionGalleryState>(
        () => AdoptionGalleryNotifier());
