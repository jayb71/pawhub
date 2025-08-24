import 'package:dartz/dartz.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

class Login {
  final AuthRepository repository;

  Login(this.repository);

  Future<Either<Failure, User>> call(
      {required String email, required String password}) {
    return repository.login(email: email, password: password);
  }
}
