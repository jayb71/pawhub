import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../repositories/sighting_repository.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sighting.dart';

class AddSighting {
  final SightingRepository repository;
  AddSighting(this.repository);

  Future<Either<Failure, Sighting>> call(XFile image, LatLng location) {
    return repository.addSighting(image, location);
  }
}
