import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/core/api/api_endpoints.dart';
import '../../../../core/providers/api_client_provider.dart';
import '../../data/models/pet_model.dart';

final myPetsProvider = FutureProvider.autoDispose<List<Pet>>((ref) async {
  final client = ref.read(apiClientProvider);
  final res = await client.get(ApiEndpoints.myPets);
  // Dio Response -> data contains parsed JSON
  final payload = res.data;
  if (payload == null) return [];
  final data = payload['pets'] as List? ?? [];
  final pets =
      data.map((e) => Pet.fromJson(e as Map<String, dynamic>)).toList();
  return pets;
});
