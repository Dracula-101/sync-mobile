import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/features/post/data/post_repository.dart';
import 'package:sync/shared/models/post_model.dart';

class FeedRepository {
  FeedRepository(this._postRepository);
  final PostRepository _postRepository;

  Future<List<PostModel>> getFeedPosts({
    required List<String> wavelengthIds,
    int page = 1,
    int limit = 10,
  }) async {
    if (wavelengthIds.isEmpty) return [];

    final results = await Future.wait(
      wavelengthIds.map(
        (id) => _postRepository
            .getCommunityPosts(id, page: page, limit: limit)
            .catchError((_) => <PostModel>[]),
      ),
    );

    final all = results.expand((list) => list).toList();
    all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all;
  }
}

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(ref.watch(postRepositoryProvider));
});
