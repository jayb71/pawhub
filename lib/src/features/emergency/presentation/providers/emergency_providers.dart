import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/core/providers/api_client_provider.dart';
import '../../data/datasources/emergency_remote_datasource.dart';
import '../../data/repositories/emergency_repository_impl.dart';
import '../../domain/usecases/report_emergency.dart';
import '../../domain/usecases/get_nearby_resources.dart';

final emergencyRemoteDataSourceProvider =
    Provider<EmergencyRemoteDataSource>((ref) {
  final client = ref.read(apiClientProvider);
  return EmergencyRemoteDataSourceImpl(client);
});

final emergencyRepositoryProvider = Provider((ref) {
  final remote = ref.read(emergencyRemoteDataSourceProvider);
  return EmergencyRepositoryImpl(remote);
});

final reportEmergencyUsecaseProvider = Provider((ref) {
  final repo = ref.read(emergencyRepositoryProvider);
  return ReportEmergency(repo);
});

final getNearbyResourcesUsecaseProvider = Provider((ref) {
  final repo = ref.read(emergencyRepositoryProvider);
  return GetNearbyResources(repo);
});
