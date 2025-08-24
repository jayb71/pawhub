import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../presentation/providers/map_state_provider.dart';
import '../widgets/marker_bottom_sheet.dart';
import '../../../../core/widgets/global_fab.dart';
import 'package:pawhub/src/core/providers/location_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();

    // get current position and move the map after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final latlng = await ref.read(currentLocationProvider.future);
        if (!mounted) return;
        setState(() => _userLocation = latlng);
        _mapController.move(latlng, 18.0);
        // fetch sightings
        Future.microtask(() =>
            ref.read(mapStateProvider.notifier).fetchNearbySightings(latlng));
        Future.microtask(() => ref
            .read(mapStateProvider.notifier)
            .fetchNearbyEmergencyResources(latlng));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not get location: $e')));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapStateProvider);
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/icons/logo.jpg',
          width: 150,
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Emergency debug panel (shows counts and first few coords)
          if (mapState.value != null)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                color: Colors.black.withOpacity(0.7),
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pets: ${mapState.value!.markers.length}  Emergencies: ${mapState.value!.emergencies.where((e) => e != null).length}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    // show first 3 emergency coords
                    ...mapState.value!.emergencies
                        .where((e) => e != null)
                        .take(3)
                        .map((e) => Text(
                              'E: ${e!.latitude.toStringAsFixed(5)}, ${e.longitude.toStringAsFixed(5)}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            )),
                  ],
                ),
              ),
            ),
          // Main map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(20.5937, 78.9629),
              initialZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
              ),
              if (mapState.value != null)
                MarkerLayer(
                  markers: [
                    // Pet markers
                    ...mapState.value!.markers.map((m) => Marker(
                          point: m.location,
                          width: 48,
                          height: 48,
                          child: GestureDetector(
                            onTap: () => showMarkerBottomSheet(context, m),
                            child: const Icon(Icons.pets,
                                size: 32, color: Colors.red),
                          ),
                        )),
                    // Emergency markers
                    ...mapState.value!.emergencies
                        .where((e) => e != null)
                        .map((e) => Marker(
                              point: LatLng(e!.latitude, e.longitude),
                              width: 48,
                              height: 48,
                              child: GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'Emergency service: ${e.description}')),
                                  );
                                },
                                child: const Icon(Icons.warning,
                                    size: 32, color: Colors.orange),
                              ),
                            )),
                    // User location marker
                    if (_userLocation != null)
                      Marker(
                        point: _userLocation!,
                        width: 36,
                        height: 36,
                        child: const Center(
                          child: Icon(Icons.location_pin, color: Colors.blue),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          // Location button
          Positioned(
            right: 12,
            bottom: 90,
            child: FloatingActionButton(
                onPressed: () async {
                  try {
                    final latlng =
                        await ref.read(currentLocationProvider.future);
                    // center map and keep a user marker
                    _mapController.move(latlng, 18);
                    setState(() => _userLocation = latlng);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not get location: $e')));
                  }
                },
                child: const Icon(Icons.my_location)),
          ),
          // Global FAB
          const Positioned(bottom: 12, right: 12, child: GlobalFAB()),
        ],
      ),
    );
  }
}
