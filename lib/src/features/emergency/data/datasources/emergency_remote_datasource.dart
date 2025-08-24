import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/emergency_report_model.dart';

abstract class EmergencyRemoteDataSource {
  Future<void> report(EmergencyReportModel model);

  /// Optionally fetch nearby emergency reports around the given coordinates.
  Future<List<EmergencyReportModel>> fetchNearbyResources(
      double lat, double lng);
}

class EmergencyRemoteDataSourceImpl implements EmergencyRemoteDataSource {
  final ApiClient client;
  EmergencyRemoteDataSourceImpl(this.client);

  @override
  Future<void> report(EmergencyReportModel model) async {
    await client.post(ApiEndpoints.emergencyReport, data: model.toJson());
  }

  @override
  Future<List<EmergencyReportModel>> fetchNearbyResources(
      double lat, double lng) async {
    final resp = await client.get(ApiEndpoints.emergencies, queryParameters: {
      'latitude': lat,
      'longitude': lng,
    });

    final data = resp.data;
    List<Map<String, dynamic>> items = [];
    if (data is List) {
      items = data.cast<Map<String, dynamic>>();
    } else if (data is Map<String, dynamic>) {
      if (data['data'] is List) {
        items = (data['data'] as List).cast<Map<String, dynamic>>();
      } else if (data['resources'] is List) {
        items = (data['resources'] as List).cast<Map<String, dynamic>>();
      }
    }

    return items.map((e) => EmergencyReportModel.fromServerJson(e)).toList();
  }
}
