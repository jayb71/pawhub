import 'package:dartz/dartz.dart';
import '../repositories/sighting_repository.dart';
import '../../../../core/errors/failures.dart';

class SelectProfile {
  final SightingRepository repository;
  SelectProfile(this.repository);

  Future<Either<Failure, void>> call(Map<String, dynamic> body) {
    return repository.selectProfile(body);
  }
}
