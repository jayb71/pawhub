import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/emergency_directory_provider.dart';
import '../widgets/resource_card.dart';

class EmergencyDirectoryScreen extends ConsumerStatefulWidget {
  const EmergencyDirectoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EmergencyDirectoryScreen> createState() =>
      _EmergencyDirectoryScreenState();
}

class _EmergencyDirectoryScreenState
    extends ConsumerState<EmergencyDirectoryScreen> {
  ResourceType _selected = ResourceType.vet;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(emergencyDirectoryProvider.notifier).fetch(_selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emergencyDirectoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Resources')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ResourceType.values.map((t) {
                final selected = t == _selected;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(t.toString().split('.').last),
                    selected: selected,
                    onSelected: (v) {
                      if (!v) return;
                      setState(() => _selected = t);
                      ref.read(emergencyDirectoryProvider.notifier).fetch(t);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: state.when(
              data: (items) => ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => ResourceCard(resource: items[i]),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
