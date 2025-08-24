import 'package:hive/hive.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';

abstract class SightingLocalDataSource {
  Future<void> saveDraft(Sighting model);
  Future<List<Sighting>> getDrafts();
}

class SightingLocalDataSourceImpl implements SightingLocalDataSource {
  final Box box;
  SightingLocalDataSourceImpl(this.box);

  @override
  Future<void> saveDraft(Sighting model) async {
    await box.put(model.id, model.toJson());
  }

  @override
  Future<List<Sighting>> getDrafts() async {
    final items = box.values
        .cast<Map>()
        .map((e) => Sighting.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return items;
  }
}
