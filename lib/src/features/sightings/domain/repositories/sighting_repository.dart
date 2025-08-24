import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sighting.dart';
import '../../data/models/create_sighting_response_model.dart';

abstract class SightingRepository {
  Future<Either<Failure, Sighting>> addSighting(XFile image, LatLng location);
  Future<Either<Failure, List<Sighting>>> getNearbySightings(LatLng location);
  Future<Either<Failure, CreateSightingResponse>> createSightingWithMatching(
      XFile image, LatLng location);

  Future<Either<Failure, void>> selectProfile(Map<String, dynamic> body);
}
