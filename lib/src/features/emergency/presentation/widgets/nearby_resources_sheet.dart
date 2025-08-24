import 'package:flutter/material.dart';
import '../../domain/entities/nearby_resource.dart';

Future<void> showNearbyResourcesSheet(
    BuildContext context, List<NearbyResource> resources) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nearby Help',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 300,
            child: ListView.builder(
              itemCount: resources.length,
              itemBuilder: (ctx, i) {
                final r = resources[i];
                return ListTile(
                  leading: const Icon(Icons.local_hospital),
                  title: Text(r.name),
                  subtitle: Text('${r.address} • ${r.distanceKm} km'),
                  trailing: ElevatedButton(
                      onPressed: () {}, child: const Text('Call')),
                );
              },
            ),
          )
        ],
      ),
    ),
  );
}
