import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/feed/data/feed_repository.dart';
import 'package:sync/shared/models/post_model.dart';

class FeedNotifier extends AsyncNotifier<List<PostModel>> {
  int _page = 1;
  bool _hasMore = true;
  String? _selectedWavelength;

  static const _limit = 10;

  @override
  Future<List<PostModel>> build() async {
    _page = 1;
    _hasMore = true;
    return _fetchPage(1);
  }

  List<String> get _wavelengthIds {
    final user = ref.read(authProvider);
    if (_selectedWavelength != null) return [_selectedWavelength!];
    return user?.joinedWavelengths ?? [];
  }

  Future<List<PostModel>> _fetchPage(int page) {
    return ref.read(feedRepositoryProvider).getFeedPosts(
          wavelengthIds: _wavelengthIds,
          page: page,
          limit: _limit,
        );
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    final current = state.value ?? [];
    final next = await _fetchPage(_page + 1);
    if (next.length < _limit) _hasMore = false;
    _page++;
    state = AsyncData([...current, ...next]);
  }

  Future<void> refresh() async {
    _page = 1;
    _hasMore = true;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }

  void filterByWavelength(String? communityId) {
    _selectedWavelength = communityId;
    refresh();
  }
}

final feedProvider =
    AsyncNotifierProvider<FeedNotifier, List<PostModel>>(FeedNotifier.new);
