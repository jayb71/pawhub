import 'package:flutter/material.dart';
import '../../data/models/matching_profile_model.dart';

// no provider access needed here

Future<void> showMatchingProfilesSheet(BuildContext context,
    List<MatchingProfile> profiles, void Function(String profileId) onSelect) {
  return showModalBottomSheet(
    context: context,
    builder: (_) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Select matching profile')),
            ...profiles.map((p) {
              print(p);
              final title = (p.name ?? p.username ?? p.animalName ?? 'Unknown');
              final id = p.id?.toString() ?? '';
              final sim = p.similarityScore != null
                  ? ' (${(p.similarityScore! * 100).toStringAsFixed(1)}%)'
                  : '';
              return ListTile(
                leading: p.thumbnailUrl != null
                    ? CircleAvatar(
                        backgroundImage: NetworkImage(p.thumbnailUrl!))
                    : const Icon(Icons.pets),
                title: Text('$title$sim'),
                subtitle: p.animalName != null ? Text(p.animalName!) : null,
                onTap: () {
                  Navigator.of(context).pop();
                  onSelect(id);
                },
              );
            }).toList(),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Create new profile'),
              onTap: () {
                Navigator.of(context).pop();
                // Let caller handle creating new profile flow
                onSelect('create_new');
              },
            )
          ],
        ),
      );
    },
  );
}
