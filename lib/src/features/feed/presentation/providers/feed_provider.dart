import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/post.dart';

class FeedNotifier extends AsyncNotifier<List<Post>> {
  static const _pageSize = 10;

  @override
  FutureOr<List<Post>> build() async {
    // initial fetch
    return await fetchPosts();
  }

  Future<List<Post>> fetchPosts({int page = 0}) async {
    final start = page * _pageSize;
    final posts = List.generate(_pageSize, (i) {
      final idx = start + i;
      return Post(
        id: 'p$idx',
        authorId: 'u${idx % 5}',
        authorName: 'User ${idx % 5}',
        authorAvatarUrl: null,
        content:
            'This is post number $idx in the community feed — sharing some paw love!',
        imageUrl:
            idx % 3 == 0 ? 'https://picsum.photos/seed/p$idx/400/300' : null,
        timestamp: DateTime.now().subtract(Duration(minutes: idx * 5)),
        likes: idx * 2,
        comments: idx,
      );
    });
    if (page == 0) {
      state = AsyncValue.data(posts);
    }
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

final feedNotifierProvider =
    AsyncNotifierProvider<FeedNotifier, List<Post>>(FeedNotifier.new);
final feedProvider = feedNotifierProvider;
