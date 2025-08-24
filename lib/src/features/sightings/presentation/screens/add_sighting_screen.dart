import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pawhub/src/core/errors/failures.dart';
import 'package:pawhub/src/core/providers/location_provider.dart';
import '../providers/add_sighting_provider.dart';
import 'package:pawhub/src/features/pets/presentation/screens/register_pet_screen.dart';
import '../widgets/matching_profiles_sheet.dart';

class AddSightingScreen extends ConsumerStatefulWidget {
  const AddSightingScreen({super.key});

  @override
  ConsumerState<AddSightingScreen> createState() => _AddSightingScreenState();
}

class _AddSightingScreenState extends ConsumerState<AddSightingScreen> {
  final MapController _mapController = MapController();
  LatLng _userLocation = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    _userLocation =
        ref.read(currentLocationProvider).value ?? LatLng(20.5937, 78.9629);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addSightingProvider);
    final data = state.value;
    // Listen for provider changes (location, profile selection, errors, success)
    ref.listen(addSightingProvider, (previous, next) {
      final loc = next.value?.location;
      if (loc != null) {
        try {
          _mapController.move(loc, 18);
        } catch (_) {}
      }

      // If server asks for profile selection, show sheet
      if (next.value?.outcome == MatchingOutcome.profileSelection) {
        final profiles = next.value?.matchingProfiles ?? [];
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showMatchingProfilesSheet(context, profiles, (selectedId) {
            if (selectedId == 'create_new') {
              // Open register pet flow so the user can create a new profile first
              Navigator.of(context)
                  .push(MaterialPageRoute(
                      builder: (_) => const RegisterPetScreen()))
                  .then((createdId) {
                // If the register flow returned a created id, call selectProfileAction
                if (createdId != null) {
                  ref.read(addSightingProvider.notifier).selectProfileAction(
                      action: 'select_existing',
                      profileId: createdId.toString());
                }
              });
            } else {
              ref.read(addSightingProvider.notifier).selectProfileAction(
                  action: 'select_existing', profileId: selectedId);
            }
          });
        });
      }

      // If sighting was matched (after selection or direct match), show success and close
      final prevOutcome = previous?.value?.outcome;
      final nextOutcome = next.value?.outcome;
      if (nextOutcome == MatchingOutcome.matchedPet &&
          prevOutcome != MatchingOutcome.matchedPet) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sighting submitted successfully')),
          );
          Navigator.of(context).pop();
        });
      }

      // Show error snackbar if provider transitioned to error
      if (next.hasError && next.error != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final err = next.error;
          String msg = 'Failed to submit sighting';
          if (err is ServerFailure) {
            msg = err.message;
          } else if (err is Exception) {
            msg = err.toString();
          } else if (err is String) {
            msg = err;
          }
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        });
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Add Sighting')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => ref.read(addSightingProvider.notifier).pickImage(),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(children: [
                    const Text('Tap to Add Photo 📷'),
                    const SizedBox(height: 8),
                    if (data != null && data.photo != null && !kIsWeb)
                      Image.file(
                        File(data.photo!.path),
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    if (data != null && data.photo != null && kIsWeb)
                      Image.network(
                        data.photo!.path,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 12),
            Container(
              height: 200,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _userLocation,
                  initialZoom: 15,
                  // Allow user to tap the map to choose a location
                  onTap: (tapPosition, latLng) {
                    // Ensure your notifier exposes setLocation(LatLng)
                    ref.read(addSightingProvider.notifier).setLocation(latLng);
                    try {
                      _mapController.move(latLng, 18);
                    } catch (_) {}
                  },
                ),
                children: [
                  TileLayer(
                      urlTemplate:
                          'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'),
                  // Show device/current location marker (blue)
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
                    // If user selected a location (sighting), show red marker
                    if (data?.location != null)
                      Marker(
                        point: data!.location!,
                        width: 48,
                        height: 48,
                        child: const Icon(Icons.location_on, color: Colors.red),
                      ),
                  ]),
                ],
              ),
            ),
            TextButton(
                onPressed: () =>
                    ref.read(addSightingProvider.notifier).determineLocation(),
                child: const Text('Use My Current Location')),
            const SizedBox(height: 12),
            const SizedBox(height: 12),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  ref.read(addSightingProvider.notifier).submitSighting(),
              child: const Text('Submit Sighting'),
            ),
            const SizedBox(height: 8),
            if (state.isLoading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
