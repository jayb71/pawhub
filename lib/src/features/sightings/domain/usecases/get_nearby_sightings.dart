import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../repositories/sighting_repository.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sighting.dart';

class GetNearbySightings {
  final SightingRepository repository;
  GetNearbySightings(this.repository);

  Future<Either<Failure, List<Sighting>>> call(LatLng location) {
    return repository.getNearbySightings(location);
  }
}
