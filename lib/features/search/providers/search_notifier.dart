import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/utils/debouncer.dart';
import 'package:sync/features/search/data/search_repository.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/user_search_result.dart';

class SearchState {
  final String query;
  final bool usersLoading;
  final bool wavelengthsLoading;
  final List<UserSearchResult> users;
  final List<CommunityModel> wavelengths;
  final String? error;

  const SearchState({
    this.query = '',
    this.usersLoading = false,
    this.wavelengthsLoading = false,
    this.users = const [],
    this.wavelengths = const [],
    this.error,
  });

  bool get isSearching => query.isNotEmpty;

  SearchState copyWith({
    String? query,
    bool? usersLoading,
    bool? wavelengthsLoading,
    List<UserSearchResult>? users,
    List<CommunityModel>? wavelengths,
    String? error,
  }) =>
      SearchState(
        query: query ?? this.query,
        usersLoading: usersLoading ?? this.usersLoading,
        wavelengthsLoading: wavelengthsLoading ?? this.wavelengthsLoading,
        users: users ?? this.users,
        wavelengths: wavelengths ?? this.wavelengths,
        error: error,
      );
}

class SearchNotifier extends Notifier<SearchState> {
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 300));

  @override
  SearchState build() {
    _loadTrending();
    return const SearchState();
  }

  Future<void> _loadTrending() async {
    state = state.copyWith(wavelengthsLoading: true);
    try {
      final trending =
          await ref.read(searchRepositoryProvider).trendingCommunities();
      state = state.copyWith(wavelengthsLoading: false, wavelengths: trending);
    } catch (e) {
      state = state.copyWith(wavelengthsLoading: false, error: e.toString());
    }
  }

  void onQueryChanged(String query) {
    state = state.copyWith(query: query);
    if (query.trim().isEmpty) {
      _debouncer.cancel();
      _loadTrending();
      return;
    }
    _debouncer.run(() => _search(query.trim()));
  }

  Future<void> _search(String query) async {
    state = state.copyWith(usersLoading: true, wavelengthsLoading: true);
    final repo = ref.read(searchRepositoryProvider);
    final results = await Future.wait([
      repo.searchUsers(query).catchError((_) => <UserSearchResult>[]),
      repo.searchCommunities(query).catchError((_) => <CommunityModel>[]),
    ]);
    state = state.copyWith(
      usersLoading: false,
      wavelengthsLoading: false,
      users: results[0] as List<UserSearchResult>,
      wavelengths: results[1] as List<CommunityModel>,
    );
  }

  void clearSearch() {
    _debouncer.cancel();
    state = const SearchState();
    _loadTrending();
  }
}

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);
