import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pawhub/src/core/providers/location_provider.dart';
import '../providers/report_emergency_notifier.dart';
import '../widgets/reported_emergencies_sheet.dart';
import '../../domain/entities/emergency_report.dart';

class ReportEmergencyScreen extends ConsumerStatefulWidget {
  const ReportEmergencyScreen({super.key});

  @override
  ConsumerState<ReportEmergencyScreen> createState() =>
      _ReportEmergencyScreenState();
}

class _ReportEmergencyScreenState extends ConsumerState<ReportEmergencyScreen> {
  String _type = 'injury';
  final _descCtrl = TextEditingController();
  final MapController _mapController = MapController();
  LatLng _userLocation = LatLng(20.5937, 78.9629);
  LatLng? _chosenLocation;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportEmergencyProvider);
    ref.listen<AsyncValue<List<EmergencyReport>>>(reportEmergencyProvider,
        (previous, next) {
      if (next is AsyncData<List<EmergencyReport>> && next.value.isNotEmpty) {
        final list = next.value;
        showReportedEmergenciesSheet(context, list);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Report Emergency')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ToggleButtons(
            isSelected: [
              _type == 'injury',
              _type == 'rescue_needed',
              _type == 'aggressive_behaviour',
              _type == 'missing_lost_pet'
            ],
            onPressed: (i) {
              setState(() {
                _type = [
                  'injury',
                  'rescue_needed',
                  'aggressive_behaviour',
                  'missing_lost_pet'
                ][i];
              });
            },
            children: const [
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Injury'),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Rescue Needed'),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Aggressive Behaviour'),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Missing/Lost Pet'),
              )
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
              controller: _descCtrl,
              decoration:
                  const InputDecoration(labelText: 'Short description')),
          const SizedBox(height: 12),
          // Location snippet: map + choose location or use current location
          Container(
              height: 200,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _userLocation,
                  initialZoom: 15,
                  onTap: (tapPosition, latLng) {
                    setState(() {
                      _chosenLocation = latLng;
                    });
                    try {
                      _mapController.move(latLng, 18);
                    } catch (_) {}
                  },
                ),
                children: [
                  TileLayer(
                      urlTemplate:
                          'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'),
                  MarkerLayer(markers: [
                    Marker(
                      point: _userLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                      ),
                    ),
                    if (_chosenLocation != null)
                      Marker(
                        point: _chosenLocation!,
                        width: 48,
                        height: 48,
                        child: const Icon(Icons.location_on, color: Colors.red),
                      ),
                  ]),
                ],
              )),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () async {
                // Determine location using currentLocationProvider
                try {
                  final latlng = await ref.read(currentLocationProvider.future);
                  setState(() {
                    _userLocation = latlng;
                    _chosenLocation = latlng;
                  });
                  try {
                    _mapController.move(latlng, 18);
                  } catch (_) {}
                } catch (e) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text('Use My Current Location')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref
                .read(reportEmergencyProvider.notifier)
                .submitReport(
                    type: _type,
                    description: _descCtrl.text,
                    lat: _chosenLocation?.latitude ?? _userLocation.latitude,
                    lng: _chosenLocation?.longitude ?? _userLocation.longitude),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Submit Emergency')),
          ),
          const SizedBox(height: 12),
          state.when(
            data: (list) => const SizedBox.shrink(),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) =>
                Text(e.toString(), style: const TextStyle(color: Colors.red)),
          )
        ]),
      ),
    );
  }
}
