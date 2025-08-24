import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/core/providers/api_client_provider.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';
import '../../data/datasources/sighting_remote_datasource.dart';
import '../../data/datasources/sighting_local_datasource.dart';
import '../../data/repositories/sighting_repository_impl.dart';
import '../../domain/usecases/get_nearby_sightings.dart';
import '../../domain/usecases/create_sighting_with_matching.dart';
import '../../domain/usecases/select_profile.dart';
import '../../domain/usecases/add_sighting.dart';

final sightingRemoteDataSourceProvider = Provider<SightingRemoteDataSource>(
    (ref) => SightingRemoteDataSourceImpl(ref.read(apiClientProvider)));

// Fallback in-memory local datasource so we don't depend on Hive being
// initialized during provider wiring. This keeps local draft behavior but
// avoids startup ordering issues.
class _InMemoryLocalDataSource implements SightingLocalDataSource {
  final Map<String, Map<String, dynamic>> _store = {};

  @override
  Future<List<Sighting>> getDrafts() async {
    return _store.values
        .map((m) => Sighting.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  @override
  Future<void> saveDraft(Sighting model) async {
    _store[model.id] = model.toJson();
  }
}

final sightingLocalDataSourceProvider =
    Provider<SightingLocalDataSource>((ref) => _InMemoryLocalDataSource());

final sightingRepositoryProvider = Provider<SightingRepositoryImpl>((ref) {
  final remote = ref.read(sightingRemoteDataSourceProvider);
  final local = ref.read(sightingLocalDataSourceProvider);
  return SightingRepositoryImpl(remote: remote, local: local);
});

final getNearbySightingsUsecaseProvider = Provider((ref) {
  final repo = ref.read(sightingRepositoryProvider);
  return GetNearbySightings(repo);
});

final addSightingUsecaseProvider = Provider((ref) {
  final repo = ref.read(sightingRepositoryProvider);
  return AddSighting(repo);
});

final createSightingWithMatchingUsecaseProvider = Provider((ref) {
  final repo = ref.read(sightingRepositoryProvider);
  return CreateSightingWithMatching(repo);
});

final selectProfileUsecaseProvider = Provider((ref) {
  final repo = ref.read(sightingRepositoryProvider);
  return SelectProfile(repo);
});
