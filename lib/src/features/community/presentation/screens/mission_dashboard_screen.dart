import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/mission_dashboard_provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MissionDashboardScreen extends ConsumerWidget {
  final String driveId;

  const MissionDashboardScreen({Key? key, required this.driveId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(missionDashboardProvider(driveId));
    return Scaffold(
      appBar: AppBar(title: const Text('Drive Dashboard')),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading dashboard')),
        data: (data) {
          final kpis = data['kpis'] as DriveKpis;
          final activities = (data['activities'] as List).cast();
          final volunteers = (data['volunteers'] as List).cast();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Text('Mission',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Date range • Details',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),

                  // KPI Row
                  Row(children: [
                    Expanded(
                        child: _kpiCard('Animals', '${kpis.animalsCovered}')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _kpiCard('Sterilized', '${kpis.sterilized}')),
                    const SizedBox(width: 8),
                    Expanded(
                        child:
                            _kpiCard('Area %', '${kpis.areaCoveragePercent}%')),
                  ]),
                  const SizedBox(height: 12),

                  // Map
                  SizedBox(
                    height: 300,
                    child: FlutterMap(
                      options: MapOptions(
                          initialCenter: LatLng(12.9716, 77.5946),
                          initialZoom: 18),
                      children: [
                        TileLayer(
                            urlTemplate:
                                'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'),
                        MarkerLayer(
                          markers: activities
                              .map((a) => Marker(
                                    width: 30,
                                    height: 30,
                                    point: (a as dynamic).location as LatLng,
                                    child: const Icon(Icons.location_on,
                                        color: Colors.red),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Activity Feed
                  Text('Activity',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...activities.map((a) => ListTile(
                      title: Text((a as dynamic).description),
                      subtitle: Text((a as dynamic).timestamp.toString()))),
                  const SizedBox(height: 12),

                  // Volunteers
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Volunteers',
                            style: Theme.of(context).textTheme.titleMedium),
                        ElevatedButton(
                            onPressed: () {}, child: const Text('Invite More'))
                      ]),
                  const SizedBox(height: 8),
                  ...volunteers
                      .map((v) => ListTile(title: Text((v as dynamic).name))),
                ]),
          );
        },
      ),
    );
  }

  Widget _kpiCard(String title, String value) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))
          ]),
        ),
      );
}
