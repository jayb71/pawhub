import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../emergency/domain/entities/nearby_resource.dart';

class ResourceCard extends StatelessWidget {
  final NearbyResource resource;
  const ResourceCard({Key? key, required this.resource}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        title: Text(resource.name),
        subtitle: Text(
            '${resource.address}\n${resource.distanceKm.toStringAsFixed(1)} km'),
        isThreeLine: true,
        trailing: Wrap(
          spacing: 8,
          children: [
            IconButton(
              icon: const Icon(Icons.call),
              onPressed: () {
                final uri = Uri(scheme: 'tel', path: resource.phone);
                launchUrl(uri);
              },
            ),
            IconButton(
              icon: const Icon(Icons.directions),
              onPressed: () async {
                // open maps using the address query (works cross-platform)
                final query = Uri.encodeComponent(resource.address);
                final uri = Uri.parse(
                    'https://www.google.com/maps/search/?api=1&query=$query');
                try {
                  await launchUrl(uri);
                } catch (_) {}
              },
            ),
          ],
        ),
      ),
    );
  }
}
