import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/adoption_gallery_provider.dart';
import '../widgets/adoption_card.dart';
import '../../../../core/widgets/skeleton_loader.dart';

class AdoptionGalleryScreen extends ConsumerWidget {
  const AdoptionGalleryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adoptionGalleryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Find a Friend')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                FilterChip(
                    label: const Text('All'),
                    onSelected: (_) => ref
                        .read(adoptionGalleryProvider.notifier)
                        .applyFilter('type', 'all')),
                FilterChip(
                    label: const Text('Dogs'),
                    selected: false,
                    onSelected: (_) => ref
                        .read(adoptionGalleryProvider.notifier)
                        .applyFilter('type', 'dogs')),
                const SizedBox(width: 8),
                FilterChip(
                    label: const Text('Cats'),
                    selected: false,
                    onSelected: (_) => ref
                        .read(adoptionGalleryProvider.notifier)
                        .applyFilter('type', 'cats')),
                const SizedBox(width: 8),
                FilterChip(
                    label: const Text('Location'),
                    selected: false,
                    onSelected: (_) => ref
                        .read(adoptionGalleryProvider.notifier)
                        .applyFilter('location', 'nearby')),
              ],
            ),
          ),
          Expanded(
            child: state.when(
              data: (data) {
                final pets = data.pets;
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8),
                  itemCount: pets.length,
                  itemBuilder: (ctx, i) => AdoptionCard(pet: pets[i]),
                );
              },
              loading: () => GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8),
                itemCount: 6,
                itemBuilder: (ctx, i) => const SkeletonLoader(),
              ),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
