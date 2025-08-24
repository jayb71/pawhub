import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/features/gamification/presentation/widgets/gamification_modal.dart';
import 'package:pawhub/src/features/pets/presentation/screens/register_pet_screen.dart';
import 'package:pawhub/src/features/pets/presentation/providers/pets_providers.dart';
import 'package:pawhub/src/features/pets/presentation/providers/mark_pet_lost_provider.dart';
import 'package:pawhub/src/core/services/location_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/profile_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(profileProvider);
    return async.when(
      data: (state) {
        final user = state.user;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  // Call logout on the auth notifier
                  await ref.read(authNotifierProvider.notifier).logout();
                  // Navigate to login using GoRouter so the router's redirect logic
                  // and history are handled correctly.
                  // ignore: use_build_context_synchronously
                  GoRouter.of(context).go('/login');
                },
              )
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                        radius: 36, child: Text(user.name.substring(0, 1))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name,
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Row(children: [
                            Text('Tier: ${user.tier}'),
                            const SizedBox(width: 8),
                            Text('${user.points} PP')
                          ]),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                              value: (user.points % 500) / 500),
                        ],
                      ),
                    ),
                    ElevatedButton(
                        onPressed: () => showGamificationModal(
                            context, user.points, user.tier),
                        child: const Text('Rewards')),
                  ],
                ),
              ),
              TabBar(controller: _tabController, tabs: const [
                Tab(text: 'My Pets'),
                Tab(text: 'My Sightings'),
                Tab(text: 'My Activity')
              ]),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // My Pets
                    Consumer(builder: (context, ref, _) {
                      final petsAsync = ref.watch(myPetsProvider);
                      return petsAsync.when(
                        data: (pets) {
                          if (pets.isEmpty) {
                            return const Center(child: Text('No pets yet'));
                          }
                          return ListView.builder(
                            itemCount: pets.length,
                            itemBuilder: (ctx, i) {
                              final pet = pets[i];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Card(
                                  child: ListTile(
                                    leading: pet.images.isNotEmpty
                                        ? Image.network(pet.images.first,
                                            width: 56,
                                            height: 56,
                                            fit: BoxFit.cover)
                                        : const CircleAvatar(
                                            child: Icon(Icons.pets)),
                                    title: Text(pet.name.isNotEmpty
                                        ? pet.name
                                        : 'Unnamed'),
                                    subtitle:
                                        Text('${pet.species} • ${pet.breed}'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.report),
                                      tooltip: 'Mark as lost',
                                      onPressed: () async {
                                        // Show dialog to collect description and optionally use current location
                                        final descController =
                                            TextEditingController();
                                        double? lat = pet.latitude;
                                        double? lng = pet.longitude;
                                        final result = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) {
                                              bool isFetching = false;
                                              return StatefulBuilder(
                                                  builder: (ctx, setState) {
                                                // create a dialog-local MapController so we can programmatically move the map
                                                final dialogMapController =
                                                    MapController();
                                                return AlertDialog(
                                                  title: const Text(
                                                      'Mark pet as lost'),
                                                  content: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      TextField(
                                                        controller:
                                                            descController,
                                                        decoration:
                                                            const InputDecoration(
                                                                labelText:
                                                                    'Description'),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      if (lat != null &&
                                                          lng != null)
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  bottom: 8.0),
                                                          child: Text(
                                                              'Last seen: ${lat!.toStringAsFixed(6)}, ${lng!.toStringAsFixed(6)}'),
                                                        ),
                                                      SizedBox(
                                                        width:
                                                            MediaQuery.of(ctx)
                                                                    .size
                                                                    .width *
                                                                0.85,
                                                        height: 150,
                                                        child: FlutterMap(
                                                          mapController:
                                                              dialogMapController,
                                                          options: MapOptions(
                                                            initialCenter:
                                                                LatLng(
                                                                    lat ??
                                                                        20.5937,
                                                                    lng ??
                                                                        78.9629),
                                                            initialZoom: 13,
                                                            onTap: (tapPos,
                                                                point) {
                                                              // update selected coords when user taps map
                                                              setState(() {
                                                                lat = point
                                                                    .latitude;
                                                                lng = point
                                                                    .longitude;
                                                              });
                                                              try {
                                                                dialogMapController
                                                                    .move(point,
                                                                        15);
                                                              } catch (_) {}
                                                            },
                                                          ),
                                                          children: [
                                                            TileLayer(
                                                              urlTemplate:
                                                                  'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
                                                            ),
                                                            MarkerLayer(
                                                                markers: [
                                                                  if (lat !=
                                                                          null &&
                                                                      lng !=
                                                                          null)
                                                                    Marker(
                                                                      point: LatLng(
                                                                          lat!,
                                                                          lng!),
                                                                      width: 36,
                                                                      height:
                                                                          36,
                                                                      child: const Icon(
                                                                          Icons
                                                                              .location_on,
                                                                          color:
                                                                              Colors.red),
                                                                    )
                                                                ])
                                                          ],
                                                        ),
                                                      ),
                                                      ElevatedButton.icon(
                                                          onPressed: isFetching
                                                              ? null
                                                              : () async {
                                                                  setState(() =>
                                                                      isFetching =
                                                                          true);
                                                                  try {
                                                                    final pos =
                                                                        await LocationService
                                                                            .getCurrentPosition();
                                                                    // update outer-scope lat/lng so submit uses them
                                                                    lat = pos
                                                                        .latitude;
                                                                    lng = pos
                                                                        .longitude;
                                                                  } catch (e) {
                                                                    // show immediate feedback
                                                                    ScaffoldMessenger.of(
                                                                            context)
                                                                        .showSnackBar(SnackBar(
                                                                            content:
                                                                                Text('Failed to get location: $e')));
                                                                  } finally {
                                                                    setState(() =>
                                                                        isFetching =
                                                                            false);
                                                                  }
                                                                },
                                                          icon: isFetching
                                                              ? const SizedBox(
                                                                  width: 16,
                                                                  height: 16,
                                                                  child: CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2))
                                                              : const Icon(Icons
                                                                  .my_location),
                                                          label: Text(isFetching
                                                              ? 'Getting location...'
                                                              : 'Use current location')),
                                                    ],
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(ctx)
                                                                .pop(false),
                                                        child: const Text(
                                                            'Cancel')),
                                                    ElevatedButton(
                                                        onPressed: () {
                                                          Navigator.of(ctx)
                                                              .pop(true);
                                                        },
                                                        child: const Text(
                                                            'Submit'))
                                                  ],
                                                );
                                              });
                                            });

                                        if (result != true) return;

                                        final description =
                                            descController.text.trim();
                                        if (description.isEmpty) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Please provide a description')));
                                          return;
                                        }

                                        // Fallback to 0.0 if coordinates unknown (server may require them)
                                        final latitude = lat ?? 0.0;
                                        final longitude = lng ?? 0.0;
                                        final isoTime = DateTime.now()
                                            .toUtc()
                                            .toIso8601String();

                                        final markFn =
                                            ref.read(markPetAsLostProvider);
                                        try {
                                          await markFn(pet.id, description,
                                              latitude, longitude, isoTime);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Pet marked as lost')));
                                        } catch (e) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(SnackBar(
                                                  content: Text(
                                                      'Failed to mark pet as lost: $e')));
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, st) =>
                            Center(child: Text('Failed to load pets: $e')),
                      );
                    }),
                    // My Sightings
                    ListView.builder(
                        itemCount: state.mySightings.length,
                        itemBuilder: (ctx, i) => Card(
                            child: ListTile(title: Text('Sighting ${i + 1}')))),
                    // My Activity
                    Center(child: Text('Recent activity')),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RegisterPetScreen())),
            child: const Icon(Icons.pets),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
