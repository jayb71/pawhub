import 'package:dartz/dartz.dart';
import '../../domain/entities/mission.dart';
import '../../domain/repositories/mission_repository.dart';
import '../datasources/mission_remote_datasource.dart';
import '../../../../core/errors/failures.dart';

class MissionRepositoryImpl implements MissionRepository {
  final MissionRemoteDataSource remote;
  MissionRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, List<Mission>>> getNearbyMissions(
      double lat, double lng) async {
    try {
      final models = await remote.fetchNearbyMissions(lat, lng);
      final list = models.map((m) => m.toEntity()).toList();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure('Failed to fetch missions'));
    }
  }
}
