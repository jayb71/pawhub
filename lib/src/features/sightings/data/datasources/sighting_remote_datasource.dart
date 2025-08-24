import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';
import '../models/create_sighting_response_model.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import 'package:path/path.dart' as p;

abstract class SightingRemoteDataSource {
  Future<Sighting> addSighting(XFile image, LatLng location);
  Future<List<Sighting>> getNearbySightings(LatLng location);
  Future<CreateSightingResponse> createSightingWithMatching(
      XFile image, LatLng location);
  Future<void> selectProfile(Map<String, dynamic> body);
}

class SightingRemoteDataSourceImpl implements SightingRemoteDataSource {
  final ApiClient client;
  SightingRemoteDataSourceImpl(this.client);

  @override
  Future<Sighting> addSighting(XFile image, LatLng location) async {
    // Send raw image bytes in the request body with latitude/longitude as query params.
    final bytes = await image.readAsBytes();
    final resp = await client.dio.post(ApiEndpoints.sightingsAdd,
        data: Stream.fromIterable([bytes]),
        queryParameters: {
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
        options: Options(headers: {
          'Content-Type': 'application/octet-stream',
          // Optionally include filename if server expects it
          'X-Filename': p.basename(image.path),
        }));
    return Sighting.fromJson(resp.data as Map<String, dynamic>);
  }

  @override
  Future<CreateSightingResponse> createSightingWithMatching(
      XFile image, LatLng location) async {
    final bytes = await image.readAsBytes();
    final resp = await client.dio.post(ApiEndpoints.sightingsAdd,
        data: Stream.fromIterable([bytes]),
        queryParameters: {
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
        options: Options(headers: {
          'Content-Type': 'application/octet-stream',
          'X-Filename': p.basename(image.path),
        }));

    return CreateSightingResponse.fromJson(
        Map<String, dynamic>.from(resp.data as Map));
  }

  @override
  Future<void> selectProfile(Map<String, dynamic> body) async {
    await client.post(ApiEndpoints.sightingsSelectProfile, data: body);
  }

  @override
  Future<List<Sighting>> getNearbySightings(LatLng location) async {
    final resp = await client.get(ApiEndpoints.sightings, queryParameters: {
      'latitude': location.latitude,
      'longitude': location.longitude,
    });
    return (resp.data as List)
        .map((e) => Sighting.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
