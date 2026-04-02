import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/features/wavelength/data/wavelength_repository.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/post_model.dart';

// ── Wavelength Detail ──────────────────────────────────────────────────────────

class WavelengthDetailNotifier
    extends FamilyAsyncNotifier<CommunityModel?, String> {
  @override
  Future<CommunityModel?> build(String communityId) async {
    return ref.read(wavelengthRepositoryProvider).getCommunity(communityId);
  }

  Future<void> join() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      isJoined: true,
      membersCount: current.membersCount + 1,
    ));
    try {
      await ref.read(wavelengthRepositoryProvider).joinWavelength(arg);
    } catch (_) {
      state = AsyncData(current);
    }
  }

  Future<void> leave() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      isJoined: false,
      membersCount: current.membersCount - 1,
    ));
    try {
      await ref.read(wavelengthRepositoryProvider).leaveWavelength(arg);
    } catch (_) {
      state = AsyncData(current);
    }
  }
}

final wavelengthDetailProvider = AsyncNotifierProviderFamily<
    WavelengthDetailNotifier, CommunityModel?, String>(
  WavelengthDetailNotifier.new,
);

// ── Wavelength Posts ───────────────────────────────────────────────────────────

class WavelengthPostsNotifier
    extends FamilyAsyncNotifier<List<PostModel>, String> {
  int _page = 1;
  bool _hasMore = true;
  static const _limit = 10;

  @override
  Future<List<PostModel>> build(String communityId) async {
    _page = 1;
    _hasMore = true;
    return ref
        .read(wavelengthRepositoryProvider)
        .getCommunityPosts(communityId, page: 1, limit: _limit);
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    final current = state.value ?? [];
    final next = await ref
        .read(wavelengthRepositoryProvider)
        .getCommunityPosts(arg, page: _page + 1, limit: _limit);
    if (next.length < _limit) _hasMore = false;
    _page++;
    state = AsyncData([...current, ...next]);
  }
}

final wavelengthPostsProvider = AsyncNotifierProviderFamily<
    WavelengthPostsNotifier, List<PostModel>, String>(
  WavelengthPostsNotifier.new,
);

// ── Create Wavelength ──────────────────────────────────────────────────────────

class CreateWavelengthState {
  final bool loading;
  final AppException? error;
  const CreateWavelengthState({this.loading = false, this.error});
  CreateWavelengthState copyWith({bool? loading, AppException? error}) =>
      CreateWavelengthState(loading: loading ?? this.loading, error: error);
}

class CreateWavelengthNotifier extends Notifier<CreateWavelengthState> {
  @override
  CreateWavelengthState build() => const CreateWavelengthState();

  Future<CommunityModel?> createWavelength({
    required String name,
    required String description,
    List<String> tagIds = const [],
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final community =
          await ref.read(wavelengthRepositoryProvider).createCommunity(
                name: name,
                description: description,
                tagIds: tagIds,
              );
      state = state.copyWith(loading: false);
      return community;
    } on AppException catch (e) {
      state = state.copyWith(loading: false, error: e);
      return null;
    }
  }
}

final createWavelengthProvider =
    NotifierProvider<CreateWavelengthNotifier, CreateWavelengthState>(
  CreateWavelengthNotifier.new,
);
