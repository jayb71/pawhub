import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/register_pet_provider.dart';
import 'dart:io';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pawhub/src/core/services/location_service.dart';

class RegisterPetScreen extends ConsumerStatefulWidget {
  const RegisterPetScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RegisterPetScreen> createState() => _RegisterPetScreenState();
}

class _RegisterPetScreenState extends ConsumerState<RegisterPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();

  final _nameCtrl = TextEditingController();
  final _speciesCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _speciesCtrl.dispose();
    _ageCtrl.dispose();
    _sexCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(registerPetProvider);
    final state = async.value ?? RegisterPetState();
    final notifier = ref.read(registerPetProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Register Pet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo uploader
              const Text('Photos',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.photos.length + 1,
                  itemBuilder: (ctx, i) {
                    if (i == state.photos.length) {
                      return GestureDetector(
                        onTap: () => notifier.pickImages(),
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.add_a_photo),
                        ),
                      );
                    }
                    final path = state.photos[i];
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                  image: FileImage(File(path)),
                                  fit: BoxFit.cover)),
                        ),
                        Positioned(
                          right: 0,
                          child: IconButton(
                              onPressed: () => notifier.removePhotoAt(i),
                              icon: const Icon(Icons.close)),
                        )
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Pet Name'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _speciesCtrl,
                  decoration: const InputDecoration(labelText: 'Species'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onChanged: (v) =>
                      notifier.updateField(name: null, species: v)),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _breedCtrl,
                  decoration: const InputDecoration(labelText: 'Breed'),
                  onChanged: (v) => notifier.updateField(breed: v)),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _ageCtrl,
                  decoration: const InputDecoration(labelText: 'Age'),
                  keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _sexCtrl,
                  decoration: const InputDecoration(labelText: 'Sex')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                      label: const Text('Sterilized'),
                      selected: state.sterilized,
                      onSelected: (v) => notifier.updateField(sterilized: v)),
                  ChoiceChip(
                      label: const Text('Vaccinated'),
                      selected: state.vaccinated,
                      onSelected: (v) => notifier.updateField(vaccinated: v)),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Location (pin on map)'),
              Container(
                height: 200,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(20.5937, 78.9629),
                    initialZoom: 13,
                    onTap: (tap, latlng) {
                      notifier.updateField(
                          lat: latlng.latitude, lng: latlng.longitude);
                    },
                  ),
                  mapController: _mapController,
                  children: [
                    TileLayer(
                        urlTemplate:
                            'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'),
                    MarkerLayer(markers: [
                      if (state.latitude != null && state.longitude != null)
                        Marker(
                          point: LatLng(state.latitude!, state.longitude!),
                          width: 48,
                          height: 48,
                          child:
                              const Icon(Icons.location_on, color: Colors.red),
                        ),
                    ])
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        final pos = await LocationService.getCurrentPosition();
                        final latlng = LatLng(pos.latitude, pos.longitude);
                        // center map and set marker
                        _mapController.move(latlng, 15);
                        notifier.updateField(
                            lat: latlng.latitude, lng: latlng.longitude);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Unable to get current location')));
                      }
                    },
                    icon: const Icon(Icons.my_location),
                    label: const Text('Use current location'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    // update notifier fields
                    notifier.updateField(
                      name: _nameCtrl.text,
                      species: _speciesCtrl.text,
                      age: int.tryParse(_ageCtrl.text),
                      sex: _sexCtrl.text,
                    );
                    try {
                      final createdId = await notifier.registerPet();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Pet registered successfully')),
                      );
                      // Pop and return created id (if available)
                      Navigator.of(context).pop(createdId);
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Failed to register pet: ${e.toString()}')),
                      );
                    }
                  },
                  child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text('Create Profile')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
