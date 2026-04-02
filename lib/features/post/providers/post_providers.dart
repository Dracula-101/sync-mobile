import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/features/post/data/post_repository.dart';
import 'package:sync/shared/models/post_model.dart';

// ── Post Detail ───────────────────────────────────────────────────────────────

class PostDetailNotifier extends FamilyAsyncNotifier<PostModel, String> {
  @override
  Future<PostModel> build(String postId) async {
    return ref.read(postRepositoryProvider).getPost(postId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(postRepositoryProvider).getPost(arg),
    );
  }
}

final postDetailProvider =
    AsyncNotifierProviderFamily<PostDetailNotifier, PostModel, String>(
  PostDetailNotifier.new,
);

// ── Like State ─────────────────────────────────────────────────────────────────

class LikeState {
  final bool isLiked;
  final int likes;
  final bool isDisliked;
  final int dislikes;

  const LikeState({
    required this.isLiked,
    required this.likes,
    required this.isDisliked,
    required this.dislikes,
  });

  LikeState copyWith({
    bool? isLiked,
    int? likes,
    bool? isDisliked,
    int? dislikes,
  }) =>
      LikeState(
        isLiked: isLiked ?? this.isLiked,
        likes: likes ?? this.likes,
        isDisliked: isDisliked ?? this.isDisliked,
        dislikes: dislikes ?? this.dislikes,
      );
}

class LikeNotifier extends FamilyNotifier<LikeState, PostModel> {
  @override
  LikeState build(PostModel post) {
    return LikeState(
      isLiked: post.isLiked,
      likes: post.likes,
      isDisliked: false,
      dislikes: post.dislikes,
    );
  }

  Future<void> toggleLike() async {
    final prev = state;
    // Optimistic update
    state = state.copyWith(
      isLiked: !state.isLiked,
      likes: state.isLiked ? state.likes - 1 : state.likes + 1,
    );
    try {
      await ref.read(postRepositoryProvider).likePost(arg.postId);
    } catch (_) {
      state = prev; // revert
    }
  }

  Future<void> toggleDislike() async {
    final prev = state;
    state = state.copyWith(
      isDisliked: !state.isDisliked,
      dislikes: state.isDisliked ? state.dislikes - 1 : state.dislikes + 1,
    );
    try {
      await ref.read(postRepositoryProvider).dislikePost(arg.postId);
    } catch (_) {
      state = prev;
    }
  }

  Future<void> toggleSave(String postId) async {
    await ref.read(postRepositoryProvider).savePost(postId);
  }
}

final likeProvider = NotifierProviderFamily<LikeNotifier, LikeState, PostModel>(
  LikeNotifier.new,
);

// ── Create Post ────────────────────────────────────────────────────────────────

class CreatePostState {
  final bool loading;
  final AppException? error;

  const CreatePostState({this.loading = false, this.error});

  CreatePostState copyWith({bool? loading, AppException? error}) =>
      CreatePostState(
        loading: loading ?? this.loading,
        error: error,
      );
}

class CreatePostNotifier extends Notifier<CreatePostState> {
  @override
  CreatePostState build() => const CreatePostState();

  Future<bool> createPost({
    required String content,
    List<File>? media,
    String? communityId,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      await ref.read(postRepositoryProvider).createPost(
            content: content,
            media: media,
            communityId: communityId,
          );
      state = state.copyWith(loading: false);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(loading: false, error: e);
      return false;
    }
  }
}

final createPostProvider =
    NotifierProvider<CreatePostNotifier, CreatePostState>(
  CreatePostNotifier.new,
);
