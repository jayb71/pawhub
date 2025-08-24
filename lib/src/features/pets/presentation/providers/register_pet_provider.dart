import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/providers/api_client_provider.dart';

class RegisterPetState {
  final List<String> photos;
  final String name;
  final String species;
  final String breed;
  final int? age;
  final String sex;
  final bool sterilized;
  final bool vaccinated;
  final double? latitude;
  final double? longitude;

  RegisterPetState({
    List<String>? photos,
    this.name = '',
    this.species = '',
    this.breed = '',
    this.age,
    this.sex = '',
    this.sterilized = false,
    this.vaccinated = false,
    this.latitude,
    this.longitude,
  }) : photos = photos ?? [];

  RegisterPetState copyWith({
    List<String>? photos,
    String? name,
    String? species,
    String? breed,
    int? age,
    String? sex,
    bool? sterilized,
    bool? vaccinated,
    double? latitude,
    double? longitude,
  }) {
    return RegisterPetState(
      photos: photos ?? this.photos,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      sterilized: sterilized ?? this.sterilized,
      vaccinated: vaccinated ?? this.vaccinated,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

class RegisterPetNotifier extends AsyncNotifier<RegisterPetState> {
  final ImagePicker _picker = ImagePicker();

  @override
  FutureOr<RegisterPetState> build() {
    return RegisterPetState();
  }

  Future<void> pickImages() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 80);
      if (picked.isNotEmpty) {
        final paths = picked.map((p) => p.path).toList();
        final current = state.value ?? RegisterPetState();
        state = AsyncValue.data(
            current.copyWith(photos: [...current.photos, ...paths]));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void removePhotoAt(int index) {
    final current = state.value ?? RegisterPetState();
    final newPhotos = List<String>.from(current.photos)..removeAt(index);
    state = AsyncValue.data(current.copyWith(photos: newPhotos));
  }

  void updateField(
      {String? name,
      String? species,
      String? breed,
      int? age,
      String? sex,
      bool? sterilized,
      bool? vaccinated,
      double? lat,
      double? lng}) {
    final current = state.value ?? RegisterPetState();
    state = AsyncValue.data(current.copyWith(
      name: name ?? current.name,
      species: species ?? current.species,
      breed: breed ?? current.breed,
      age: age ?? current.age,
      sex: sex ?? current.sex,
      sterilized: sterilized ?? current.sterilized,
      vaccinated: vaccinated ?? current.vaccinated,
      latitude: lat ?? current.latitude,
      longitude: lng ?? current.longitude,
    ));
  }

  Future<dynamic> registerPet() async {
    final current = state.value ?? RegisterPetState();
    if (current.name.isEmpty || current.species.isEmpty) {
      state = AsyncValue.error(
          Exception('Name and species are required'), StackTrace.current);
      throw Exception('Name and species are required');
    }
    if (current.latitude == null || current.longitude == null) {
      state = AsyncValue.error(
          Exception('Please pick a location on the map'), StackTrace.current);
      throw Exception('Please pick a location on the map');
    }

    state = const AsyncValue.loading();
    try {
      final client = ref.read(apiClientProvider);
      final payload = {
        'name': current.name,
        'species': current.species,
        'breed': current.breed,
        'is_sterilized': current.sterilized,
        'longitude': current.longitude,
        'latitude': current.latitude,
      };
      final resp = await client.post(ApiEndpoints.registerPet, data: payload);
      if (resp.statusCode != null &&
          resp.statusCode! >= 200 &&
          resp.statusCode! < 300) {
        // success - attempt to extract created id from response
        final data = resp.data;
        dynamic createdId;
        if (data is Map) {
          if (data['id'] != null)
            createdId = data['id'];
          else if (data['pet'] is Map && data['pet']['id'] != null)
            createdId = data['pet']['id'];
          else if (data['data'] is Map && data['data']['id'] != null)
            createdId = data['data']['id'];
        }
        // clear form
        state = AsyncValue.data(RegisterPetState());
        return createdId;
      } else {
        state = AsyncValue.error(
            Exception('Failed to register pet: ${resp.statusCode}'),
            StackTrace.current);
        throw Exception('Failed to register pet: ${resp.statusCode}');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final registerPetProvider =
    AsyncNotifierProvider<RegisterPetNotifier, RegisterPetState>(
        () => RegisterPetNotifier());
