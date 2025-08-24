import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../repositories/sighting_repository.dart';
import '../../data/models/create_sighting_response_model.dart';
import '../../../../core/errors/failures.dart';

class CreateSightingWithMatching {
  final SightingRepository repository;
  CreateSightingWithMatching(this.repository);

  Future<Either<Failure, CreateSightingResponse>> call(
      XFile image, LatLng location) {
    return repository.createSightingWithMatching(image, location);
  }
}
