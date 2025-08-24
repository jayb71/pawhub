import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawhub/src/core/providers/location_provider.dart';

// Sightings & emergencies providers
import 'package:pawhub/src/features/home/presentation/providers/map_state_provider.dart';
import 'package:pawhub/src/features/directory/presentation/providers/emergency_directory_provider.dart';
import 'package:pawhub/src/features/emergency/domain/entities/nearby_resource.dart';
import 'package:pawhub/src/features/home/presentation/widgets/marker_bottom_sheet.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

enum FeedTab { all, sightings, emergencies }

class _FeedScreenState extends ConsumerState<FeedScreen> {
  FeedTab _selected = FeedTab.all;

  @override
  void initState() {
    super.initState();
    // Prime providers with sample data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() async {
        // Prime providers with sample data if needed and fetch after first frame
        final latlng = await ref.read(currentLocationProvider.future);

        await ref.read(mapStateProvider.notifier).fetchNearbySightings(latlng);
        await ref
            .read(emergencyDirectoryProvider.notifier)
            .fetch(ResourceType.vet);
      });
    });
  }

  Widget _buildCardForSighting(Sighting s) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => showMarkerBottomSheet(context, s),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: s.imageUrl,
              fit: BoxFit.cover,
              placeholder: (ctx, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (ctx, url, err) =>
                  const Center(child: Icon(Icons.broken_image)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black54],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.species,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      Text(s.breed ?? ''),
                      Text('${s.created_at}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForResource(NearbyResource r) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              color: Colors.grey.shade200,
              child: const Center(child: Icon(Icons.local_hospital, size: 48)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(r.address,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('${r.distanceKm.toStringAsFixed(1)} km away',
                      style:
                          const TextStyle(color: Colors.black45, fontSize: 12)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sightingsState = ref.watch(mapStateProvider);
    final emergencyState = ref.watch(emergencyDirectoryProvider);
    // also read emergencies from map state (server reports)
    final mapEmergencies = ref.watch(mapStateProvider).when(
        data: (m) =>
            m.emergencies.where((e) => e != null).map((e) => e!).toList(),
        loading: () => <dynamic>[],
        error: (_, __) => <dynamic>[]);

    return Scaffold(
      appBar: AppBar(title: const Text('Feed')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                FilterChip(
                    label: const Text('Sightings'),
                    selected: _selected == FeedTab.sightings,
                    onSelected: (_) =>
                        setState(() => _selected = FeedTab.sightings)),
                const SizedBox(width: 8),
                FilterChip(
                    label: const Text('Emergencies'),
                    selected: _selected == FeedTab.emergencies,
                    onSelected: (_) =>
                        setState(() => _selected = FeedTab.emergencies)),
                const SizedBox(width: 8),
                FilterChip(
                    label: const Text('All'),
                    selected: _selected == FeedTab.all,
                    onSelected: (_) => setState(() => _selected = FeedTab.all)),
              ],
            ),
          ),
          Expanded(
            child: Builder(builder: (context) {
              // show sightings grid
              if (_selected == FeedTab.sightings) {
                return sightingsState.when(
                    data: (m) {
                      final items = m.markers;
                      return GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.85,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8),
                        itemCount: items.length,
                        itemBuilder: (ctx, i) =>
                            _buildCardForSighting(items[i]),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => Center(child: Text('Error: $e')));
              }

              // show emergencies grid (prefer server emergency reports from map state)
              if (_selected == FeedTab.emergencies) {
                // if we have map emergencies, show them; else fallback to directory provider
                if (mapEmergencies.isNotEmpty) {
                  final items = mapEmergencies.cast();
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8),
                    itemCount: items.length,
                    itemBuilder: (ctx, i) {
                      final e = items[i];
                      // build a simple card for EmergencyReport
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.description,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text('Lat: ${e.latitude.toStringAsFixed(5)}'),
                              Text('Lng: ${e.longitude.toStringAsFixed(5)}'),
                              const Spacer(),
                              Text(e.emergency_type ?? '',
                                  style: const TextStyle(
                                      color: Colors.black54, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }

                // fallback to directory provider (dummy data)
                return emergencyState.when(
                    data: (list) => GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.85,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8),
                          itemCount: list.length,
                          itemBuilder: (ctx, i) =>
                              _buildCardForResource(list[i]),
                        ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => Center(child: Text('Error: $e')));
              }

              // All: combine sightings and map emergencies into one grid
              return sightingsState.when(
                  data: (m) {
                    final combined = <dynamic>[];
                    combined.addAll(m.markers);
                    combined.addAll(mapEmergencies);

                    return GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8),
                      itemCount: combined.length,
                      itemBuilder: (ctx, i) {
                        final it = combined[i];
                        if (it is Sighting) return _buildCardForSighting(it);
                        // assume EmergencyReport-like object
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.description ?? '',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(
                                    'Lat: ${it.latitude?.toStringAsFixed(5) ?? ''}'),
                                Text(
                                    'Lng: ${it.longitude?.toStringAsFixed(5) ?? ''}'),
                                const Spacer(),
                                Text(it.emergency_type ?? '',
                                    style: const TextStyle(
                                        color: Colors.black54, fontSize: 12)),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Error: $e')));
            }),
          )
        ],
      ),
    );
  }
}
