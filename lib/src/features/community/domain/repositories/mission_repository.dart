import '../../domain/entities/mission.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class MissionRepository {
  Future<Either<Failure, List<Mission>>> getNearbyMissions(
      double lat, double lng);
}
