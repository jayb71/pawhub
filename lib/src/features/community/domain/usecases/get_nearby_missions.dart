import '../repositories/mission_repository.dart';
import '../../domain/entities/mission.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

class GetNearbyMissions {
  final MissionRepository repository;
  GetNearbyMissions(this.repository);

  Future<Either<Failure, List<Mission>>> call(double lat, double lng) async {
    return repository.getNearbyMissions(lat, lng);
  }
}
