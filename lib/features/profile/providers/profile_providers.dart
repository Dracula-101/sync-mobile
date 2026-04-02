import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/profile/data/profile_repository.dart';
import 'package:sync/shared/models/comment_model.dart';
import 'package:sync/shared/models/post_model.dart';
import 'package:sync/shared/models/user_search_result.dart';

// ── Profile Detail ─────────────────────────────────────────────────────────────

class ProfileNotifier extends FamilyAsyncNotifier<UserSearchResult?, String> {
  @override
  Future<UserSearchResult?> build(String userId) async {
    return ref.read(profileRepositoryProvider).getUserById(userId);
  }

  Future<void> follow() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(isFollowing: true));
    try {
      await ref.read(profileRepositoryProvider).followUser(arg);
    } catch (_) {
      state = AsyncData(current);
    }
  }

  Future<void> unfollow() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(isFollowing: false));
    try {
      await ref.read(profileRepositoryProvider).unfollowUser(arg);
    } catch (_) {
      state = AsyncData(current);
    }
  }

  Future<void> block() async {
    await ref.read(profileRepositoryProvider).blockUser(arg);
    state = AsyncData(state.value?.copyWith(isBlocked: true));
  }

  Future<void> unblock() async {
    await ref.read(profileRepositoryProvider).unblockUser(arg);
    state = AsyncData(state.value?.copyWith(isBlocked: false));
  }
}

final profileProvider =
    AsyncNotifierProviderFamily<ProfileNotifier, UserSearchResult?, String>(
  ProfileNotifier.new,
);

// ── User Posts ─────────────────────────────────────────────────────────────────

class UserPostsNotifier extends FamilyAsyncNotifier<List<PostModel>, String> {
  @override
  Future<List<PostModel>> build(String userId) async {
    return ref.read(profileRepositoryProvider).getUserPosts(userId);
  }
}

final userPostsProvider =
    AsyncNotifierProviderFamily<UserPostsNotifier, List<PostModel>, String>(
  UserPostsNotifier.new,
);

// ── User Comments ──────────────────────────────────────────────────────────────

class UserCommentsNotifier
    extends FamilyAsyncNotifier<List<CommentModel>, String> {
  @override
  Future<List<CommentModel>> build(String userId) async {
    return ref.read(profileRepositoryProvider).getUserComments(userId);
  }
}

final userCommentsProvider = AsyncNotifierProviderFamily<UserCommentsNotifier,
    List<CommentModel>, String>(
  UserCommentsNotifier.new,
);

// ── Edit Profile ───────────────────────────────────────────────────────────────

class EditProfileState {
  final bool loading;
  final AppException? error;
  const EditProfileState({this.loading = false, this.error});
  EditProfileState copyWith({bool? loading, AppException? error}) =>
      EditProfileState(loading: loading ?? this.loading, error: error);
}

class EditProfileNotifier extends Notifier<EditProfileState> {
  @override
  EditProfileState build() => const EditProfileState();

  Future<bool> updateProfile({
    String? bio,
    File? profilePhoto,
    File? backgroundPhoto,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final updated = await ref.read(profileRepositoryProvider).updateProfile(
            bio: bio,
            profilePhoto: profilePhoto,
            backgroundPhoto: backgroundPhoto,
          );
      ref.read(authProvider.notifier).setUser(updated);
      state = state.copyWith(loading: false);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(loading: false, error: e);
      return false;
    }
  }
}

final editProfileProvider =
    NotifierProvider<EditProfileNotifier, EditProfileState>(
  EditProfileNotifier.new,
);
