import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/api_client_provider.dart';
import '../../../../core/api/api_endpoints.dart';

/// Exposes a callable function that marks a pet as lost by POSTing the
/// required payload to the API. Usage:
/// final markAsLost = ref.read(markPetAsLostProvider);
/// await markAsLost(petId, description, lat, lng, isoDatetime);
final markPetAsLostProvider = Provider<
    Future<void> Function(int petId, String description, double latitude,
        double longitude, String lastSeenTime)>(
  (ref) {
    return (int petId, String description, double latitude, double longitude,
        String lastSeenTime) async {
      final client = ref.read(apiClientProvider);
      final payload = {
        'pet_id': petId,
        'description': description,
        'last_seen_longitude': longitude,
        'last_seen_latitude': latitude,
        'last_seen_time': lastSeenTime,
      };
      await client.post(ApiEndpoints.markPetAsLost, data: payload);
      // Expect a 2xx response for success; otherwise Dio will throw.
      return;
    };
  },
);
