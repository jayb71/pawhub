import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/emergency_report.dart';
import '../../domain/repositories/emergency_repository.dart';
import '../datasources/emergency_remote_datasource.dart';
import '../models/emergency_report_model.dart';

class EmergencyRepositoryImpl implements EmergencyRepository {
  final EmergencyRemoteDataSource remote;

  EmergencyRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, Unit>> reportEmergency(EmergencyReport report) async {
    try {
      final model = EmergencyReportModel(
        id: report.id,
        description: report.description,
        latitude: report.latitude,
        longitude: report.longitude,
        emergency_type: report.emergency_type,
      );

      await remote.report(model);
      return Right(unit);
    } catch (e) {
      return Left(ServerFailure('Failed to report'));
    }
  }

  @override
  Future<Either<Failure, List<EmergencyReport>>> fetchNearbyReports(
      double lat, double lng) async {
    try {
      final models = await remote.fetchNearbyResources(lat, lng);
      final list = models.map((m) => m.toEntity()).toList();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure('Failed to fetch nearby reports'));
    }
  }
}
