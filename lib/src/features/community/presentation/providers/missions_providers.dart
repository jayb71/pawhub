import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/providers/api_client_provider.dart';
import '../../data/datasources/mission_remote_datasource.dart';
import '../../data/repositories/mission_repository_impl.dart';
import '../../domain/usecases/get_nearby_missions.dart';
import '../../domain/entities/mission.dart';

final missionRemoteDataSourceProvider =
    Provider<MissionRemoteDataSource>((ref) {
  final client = ref.read(apiClientProvider);
  return MissionRemoteDataSourceImpl(client);
});

final missionRepositoryProvider = Provider((ref) {
  final remote = ref.read(missionRemoteDataSourceProvider);
  return MissionRepositoryImpl(remote);
});

final getNearbyMissionsUsecaseProvider = Provider((ref) {
  final repo = ref.read(missionRepositoryProvider);
  return GetNearbyMissions(repo);
});

class MissionsNotifier extends AutoDisposeAsyncNotifier<List<Mission>> {
  @override
  Future<List<Mission>> build() async {
    return [];
  }

  Future<void> fetchNearby(LatLng location) async {
    state = const AsyncValue.loading();
    try {
      final usecase = ref.read(getNearbyMissionsUsecaseProvider);
      final res = await usecase(location.latitude, location.longitude);
      res.fold((l) => state = AsyncValue.error(l, StackTrace.current),
          (r) => state = AsyncValue.data(r));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final missionsNotifierProvider =
    AsyncNotifierProvider.autoDispose<MissionsNotifier, List<Mission>>(
        MissionsNotifier.new);

final missionsProvider = missionsNotifierProvider;
