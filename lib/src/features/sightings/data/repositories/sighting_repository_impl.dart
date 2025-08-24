import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sighting.dart';
import '../models/create_sighting_response_model.dart';
import '../../domain/repositories/sighting_repository.dart';
import '../datasources/sighting_remote_datasource.dart';
import '../datasources/sighting_local_datasource.dart';

class SightingRepositoryImpl implements SightingRepository {
  final SightingRemoteDataSource remote;
  final SightingLocalDataSource local;

  SightingRepositoryImpl({required this.remote, required this.local});

  @override
  Future<Either<Failure, Sighting>> addSighting(
      XFile image, LatLng location) async {
    try {
      // attempt remote add; fallback to local draft on failure
      try {
        final res = await remote.addSighting(image, location);
        return Right(res.toEntity());
      } catch (e) {
        // save as draft locally and return failure to caller
        await local.saveDraft(Sighting(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: null,
          location: location,
          species: '',
          breed: null,
          type: '',
          imageUrl: image.path,
          created_at: DateTime.now(),
          reported_by: '',
        ));
        return Left(ServerFailure('Failed to upload sighting; saved as draft'));
      }
    } catch (e) {
      return Left(ServerFailure('Unknown error'));
    }
  }

  @override
  Future<Either<Failure, List<Sighting>>> getNearbySightings(
      LatLng location) async {
    try {
      final res = await remote.getNearbySightings(location);
      return Right(res.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure('Failed to fetch nearby sightings'));
    }
  }

  @override
  Future<Either<Failure, CreateSightingResponse>> createSightingWithMatching(
      XFile image, LatLng location) async {
    try {
      final res = await remote.createSightingWithMatching(image, location);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
      // return Left(ServerFailure('Failed to create sighting'));
    }
  }

  @override
  Future<Either<Failure, void>> selectProfile(Map<String, dynamic> body) async {
    try {
      await remote.selectProfile(body);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to select profile'));
    }
  }
}
