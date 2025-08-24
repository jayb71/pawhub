import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/add_sighting_notifier.dart';

class MatchingResultWidget extends ConsumerWidget {
  const MatchingResultWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addSightingProvider);
    final data = state.value;
    if (data == null) return const SizedBox.shrink();

    switch (data.outcome) {
      case MatchingOutcome.matchedStray:
        return Card(
          color: Colors.orange.shade100,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Matched to stray profile: STRAY-123',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: [
                  ElevatedButton(
                      onPressed: () {}, child: const Text('Confirm Update')),
                  const SizedBox(width: 8),
                  OutlinedButton(
                      onPressed: () {}, child: const Text('Create New'))
                ])
              ],
            ),
          ),
        );
      case MatchingOutcome.matchedPet:
        return Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Matched to registered pet: 'Buddy'"),
                ElevatedButton(
                    onPressed: () {}, child: const Text('Notify Owner'))
              ],
            ),
          ),
        );
      case MatchingOutcome.unmatched:
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('No match found. Create a Sighting Profile?'),
              const SizedBox(height: 8),
              TextField(
                  decoration:
                      const InputDecoration(labelText: 'Name the sighting')),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: () {}, child: const Text('Create'))
            ]),
          ),
        );
      case MatchingOutcome.none:
        return const SizedBox.shrink();
    }
  }
}
