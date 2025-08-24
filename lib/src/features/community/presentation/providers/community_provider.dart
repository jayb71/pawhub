import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/community_post.dart';

class CommunityNotifier extends AutoDisposeAsyncNotifier<List<CommunityPost>> {
  static const _pageSize = 10;

  @override
  FutureOr<List<CommunityPost>> build() async {
    return await fetchPosts();
  }

  Future<List<CommunityPost>> fetchPosts({int page = 0}) async {
    // Placeholder removed: return empty list so UI shows missions only.
    final posts = <CommunityPost>[];
    if (page == 0) state = AsyncValue.data(posts);
    return posts;
  }

  Future<void> fetchMorePosts() async {
    final current = state.value ?? [];
    final nextPage = (current.length / _pageSize).floor();
    state = const AsyncValue.loading();
    try {
      final more = await fetchPosts(page: nextPage);
      state = AsyncValue.data([...current, ...more]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final list = await fetchPosts(page: 0);
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Providers kept with the same public names used across the app so callers
/// don't need to change when removing codegen.
final communityNotifierProvider =
    AsyncNotifierProvider.autoDispose<CommunityNotifier, List<CommunityPost>>(
        CommunityNotifier.new);
final communityProvider = communityNotifierProvider;
