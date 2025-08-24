import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/mission_model.dart';

abstract class MissionRemoteDataSource {
  Future<List<MissionModel>> fetchNearbyMissions(
      double latitude, double longitude);
}

class MissionRemoteDataSourceImpl implements MissionRemoteDataSource {
  final ApiClient client;
  MissionRemoteDataSourceImpl(this.client);

  @override
  Future<List<MissionModel>> fetchNearbyMissions(
      double latitude, double longitude) async {
    final resp =
        await client.get(ApiEndpoints.missionsNearby, queryParameters: {
      'latitude': latitude,
      'longitude': longitude,
    });
    final data = resp.data;
    if (data is List) {
      return data
          .map((e) => MissionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }
}
