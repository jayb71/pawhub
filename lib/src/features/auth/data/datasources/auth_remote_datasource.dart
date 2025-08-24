import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(
      String name, String username, String email, String password);
}

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient client;

  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final resp = await client.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });

      return UserModel.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw ServerException(
            e.response?.data['error'] ?? 'Invalid credentials');
      }
      throw ServerException(e.message ?? 'Server error');
    }
  }

  @override
  Future<UserModel> register(
      String name, String username, String email, String password) async {
    try {
      final resp = await client.post(ApiEndpoints.register, data: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
      });

      return UserModel.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw ServerException(e.response?.data['error'] ?? 'Invalid attempt');
      }
      throw ServerException(e.message ?? 'Server error');
    }
  }
}
