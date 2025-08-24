import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/emergency_report.dart';

abstract class EmergencyRepository {
  Future<Either<Failure, Unit>> reportEmergency(EmergencyReport report);

  Future<Either<Failure, List<EmergencyReport>>> fetchNearbyReports(
      double lat, double lng);
}
