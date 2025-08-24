import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/emergency_repository.dart';
import '../entities/emergency_report.dart';

class GetNearbyResources {
  final EmergencyRepository repository;
  GetNearbyResources(this.repository);

  Future<Either<Failure, List<EmergencyReport>>> call(double lat, double lng) {
    return repository.fetchNearbyReports(lat, lng);
  }
}
