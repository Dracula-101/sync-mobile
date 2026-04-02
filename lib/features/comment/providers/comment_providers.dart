import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/features/comment/data/comment_repository.dart';
import 'package:sync/shared/models/comment_model.dart';

// ── Comments ──────────────────────────────────────────────────────────────────

class CommentsNotifier extends FamilyAsyncNotifier<List<CommentModel>, String> {
  @override
  Future<List<CommentModel>> build(String postId) async {
    return ref.read(commentRepositoryProvider).getComments(postId);
  }

  Future<void> addComment(String content) async {
    final postId = arg;
    final repo = ref.read(commentRepositoryProvider);
    try {
      final comment =
          await repo.createComment(postId: postId, content: content);
      state = AsyncData([comment, ...state.value ?? []]);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> deleteComment(String commentId) async {
    final repo = ref.read(commentRepositoryProvider);
    await repo.deleteComment(commentId);
    state = AsyncData(
      (state.value ?? []).where((c) => c.commentId != commentId).toList(),
    );
  }
}

final commentsProvider =
    AsyncNotifierProviderFamily<CommentsNotifier, List<CommentModel>, String>(
  CommentsNotifier.new,
);

// ── Replies ───────────────────────────────────────────────────────────────────

typedef ReplyArgs = ({String postId, String commentId});

class RepliesNotifier
    extends FamilyAsyncNotifier<List<CommentModel>, ReplyArgs> {
  @override
  Future<List<CommentModel>> build(ReplyArgs args) async {
    return ref
        .read(commentRepositoryProvider)
        .getReplies(args.postId, args.commentId);
  }

  Future<void> addReply(String content) async {
    final repo = ref.read(commentRepositoryProvider);
    final reply = await repo.createReply(
      postId: arg.postId,
      parentCommentId: arg.commentId,
      content: content,
    );
    state = AsyncData([...state.value ?? [], reply]);
  }
}

final repliesProvider =
    AsyncNotifierProviderFamily<RepliesNotifier, List<CommentModel>, ReplyArgs>(
  RepliesNotifier.new,
);
