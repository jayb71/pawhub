import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/features/community/presentation/providers/community_provider.dart'
    as community_prov;
import 'package:pawhub/src/features/community/presentation/providers/missions_providers.dart'
    as missions_prov;
import 'package:pawhub/src/core/services/location_service.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/mission.dart';
import '../widgets/community_post_card.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Try to fetch nearby missions once on open (ignore location errors)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final pos = await LocationService.getCurrentPosition();
        ref
            .read(missions_prov.missionsProvider.notifier)
            .fetchNearby(LatLng(pos.latitude, pos.longitude));
      } catch (_) {}
    });
  }

  void _onScroll() {
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (max - current < 200) {
      ref.read(community_prov.communityProvider.notifier).fetchMorePosts();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final feed = ref.watch(community_prov.communityProvider);
    final missions = ref.watch(missions_prov.missionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: missions.when(
        data: (ms) => Column(
          children: [
            if (ms.isNotEmpty)
              SizedBox(
                height: 250,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: ms.length,
                  itemBuilder: (context, idx) {
                    final m = ms[idx];
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SizedBox(
                          width: width - 10, child: _MissionCard(mission: m)),
                    );
                  },
                ),
              ),
            Expanded(
              child: feed.when(
                data: (posts) {
                  // If there are no community posts, just show an empty area
                  // so missions remain the primary visible content.
                  if (posts.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => ref
                          .read(community_prov.communityProvider.notifier)
                          .refresh(),
                      child: ListView(
                        children: const [SizedBox(height: 8)],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(community_prov.communityProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: posts.length + 1,
                      itemBuilder: (context, index) {
                        if (index >= posts.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final post = posts[index];
                        return CommunityPostCard(post: post);
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('Error loading feed')),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading missions')),
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {},
      //   icon: const Icon(Icons.add),
      //   label: const Text('New post'),
      //   elevation: 2,
      // ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final Mission mission;

  const _MissionCard({required this.mission});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 1.5,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surface,
      shadowColor: theme.shadowColor.withOpacity(0.2),
      surfaceTintColor: theme.colorScheme.primary.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mission.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Mission type badge
                if (mission.missionTypeDisplay != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      mission.missionTypeDisplay!,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),

                // Description
                Text(
                  mission.description ?? '',
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                const SizedBox(height: 4),

                // Location with icon
                if (mission.city != null)
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          '${mission.city}${mission.area != null ? ', ' + mission.area! : ''}',
                          style:
                              theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            // Footer with actions
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {},
                        child: Icon(Icons.thumb_up_alt_outlined,
                            size: 32, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 2),
                      Text('0', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {},
                        child: Icon(Icons.comment_outlined,
                            size: 32, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {},
                        child: Icon(Icons.share_outlined,
                            size: 32, color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
