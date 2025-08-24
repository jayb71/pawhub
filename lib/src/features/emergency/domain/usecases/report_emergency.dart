import 'package:dartz/dartz.dart';
import '../repositories/emergency_repository.dart';
import '../../../../core/errors/failures.dart';
import '../entities/emergency_report.dart';

class ReportEmergency {
  final EmergencyRepository repository;
  ReportEmergency(this.repository);

  Future<Either<Failure, Unit>> call(EmergencyReport report) {
    return repository.reportEmergency(report);
  }
}
