import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class CreateDriveScreen extends StatefulWidget {
  const CreateDriveScreen({Key? key}) : super(key: key);

  @override
  State<CreateDriveScreen> createState() => _CreateDriveScreenState();
}

class _CreateDriveScreenState extends State<CreateDriveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  DateTime? _start;
  DateTime? _end;
  double _radius = 5; // km
  LatLng _center = LatLng(12.9716, 77.5946);
  final List<String> _objectives = [];

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final start = await showDatePicker(
        context: context,
        initialDate: now,
        firstDate: now,
        lastDate: now.add(const Duration(days: 365)));
    if (start == null) return;
    final end = await showDatePicker(
        context: context,
        initialDate: start.add(const Duration(days: 1)),
        firstDate: start,
        lastDate: now.add(const Duration(days: 365)));
    if (end == null) return;
    setState(() {
      _start = start;
      _end = end;
    });
  }

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    // simulate sending to backend
    Future.microtask(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Drive created')));
      Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Drive')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _desc,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 8),
            ListTile(
                title: Text(_start == null
                    ? 'Pick Start/End dates'
                    : 'From ${_start!.toLocal()} to ${_end!.toLocal()}'),
                trailing: ElevatedButton(
                    onPressed: _pickDateRange, child: const Text('Pick'))),
            const SizedBox(height: 8),
            SizedBox(
              height: 220,
              child: FlutterMap(
                options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 18,
                    onTap: (tapPos, point) => setState(() => _center = point)),
                children: [
                  TileLayer(
                      urlTemplate:
                          'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'),
                  MarkerLayer(markers: [
                    Marker(
                      point: _center,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_on, color: Colors.red),
                    )
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Radius: ${_radius.toStringAsFixed(1)} km'),
            Slider(
                value: _radius,
                min: 1,
                max: 50,
                divisions: 49,
                label: '${_radius.toStringAsFixed(1)}km',
                onChanged: (v) => setState(() => _radius = v)),
            const SizedBox(height: 8),
            TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Objectives (comma separated)'),
                onChanged: (v) {
                  _objectives.clear();
                  _objectives.addAll(v
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty));
                }),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: _create, child: const Text('Create Drive'))
          ]),
        ),
      ),
    );
  }
}
