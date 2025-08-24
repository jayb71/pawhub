import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pawhub/src/features/sightings/domain/entities/sighting.dart';

Future<void> showMarkerBottomSheet(BuildContext context, Sighting marker) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          CachedNetworkImage(
              imageUrl: marker.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker.species,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                if (marker.breed != null) Text(marker.breed!),
                const SizedBox(height: 6),
                if (marker.name != null)
                  Text('Name: ${marker.name!}',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text('Type: ${marker.type}',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text('Seen ${marker.created_at.toLocal()}'),
                const SizedBox(height: 6),
                Text('Reported by: ${marker.reported_by}'),
              ],
            ),
          )
        ],
      ),
    ),
  );
}
