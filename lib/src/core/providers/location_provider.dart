import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

/// One-shot provider that returns the current user location as a [LatLng].
final currentLocationProvider = FutureProvider<LatLng>((ref) async {
  final pos = await LocationService.getCurrentPosition();
  return LatLng(pos.latitude, pos.longitude);
});

/// Stream provider that emits location updates using Geolocator's stream.
/// Consumers can use this when they need live location updates.
final currentLocationStreamProvider = StreamProvider<LatLng>((ref) {
  final stream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
  ).map((pos) => LatLng(pos.latitude, pos.longitude));
  return stream;
});
