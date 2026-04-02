import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/date_formatter.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/comment/providers/comment_providers.dart';
import 'package:sync/features/comment/widgets/comment_input_bar.dart';
import 'package:sync/features/comment/widgets/comment_tile.dart';
import 'package:sync/features/post/providers/post_providers.dart';
import 'package:sync/shared/models/post_model.dart';
import 'package:sync/shared/widgets/error_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final PostArgs args;
  const PostDetailScreen({super.key, required this.args});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  String? _replyToCommentId;
  String? _replyToUsername;

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(postDetailProvider(widget.args.postId));
    final currentUser = ref.watch(authProvider);

    return Scaffold(
      body: postAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref
              .read(postDetailProvider(widget.args.postId).notifier)
              .refresh(),
        ),
        data: (post) => _PostDetailBody(
          post: post,
          currentUserId: currentUser?.userId ?? '',
          replyToCommentId: _replyToCommentId,
          replyToUsername: _replyToUsername,
          onSetReply: (id, username) => setState(() {
            _replyToCommentId = id;
            _replyToUsername = username;
          }),
          onCancelReply: () => setState(() {
            _replyToCommentId = null;
            _replyToUsername = null;
          }),
        ),
      ),
    );
  }
}

class _PostDetailBody extends ConsumerWidget {
  final PostModel post;
  final String currentUserId;
  final String? replyToCommentId;
  final String? replyToUsername;
  final void Function(String id, String username) onSetReply;
  final VoidCallback onCancelReply;

  const _PostDetailBody({
    required this.post,
    required this.currentUserId,
    this.replyToCommentId,
    this.replyToUsername,
    required this.onSetReply,
    required this.onCancelReply,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeState = ref.watch(likeProvider(post));
    final commentsAsync = ref.watch(commentsProvider(post.postId));
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                title: Text(
                  'Post',
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (post.media.isNotEmpty)
                      Hero(
                        tag: post.postId,
                        child: CachedNetworkImage(
                          imageUrl: post.media.first,
                          width: double.infinity,
                          height: 260,
                          fit: BoxFit.cover,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AuthorRow(post: post, muted: muted),
                          const SizedBox(height: 12),
                          Text(
                            post.content,
                            style:
                                GoogleFonts.inter(fontSize: 15, height: 1.55),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormatter.fullFormat(post.createdAt),
                            style:
                                GoogleFonts.inter(fontSize: 12, color: muted),
                          ),
                          const SizedBox(height: 16),
                          _StatsRow(
                            likeState: likeState,
                            post: post,
                            muted: muted,
                            onLike: () => ref
                                .read(likeProvider(post).notifier)
                                .toggleLike(),
                            onDislike: () => ref
                                .read(likeProvider(post).notifier)
                                .toggleDislike(),
                            onSave: () => ref
                                .read(likeProvider(post).notifier)
                                .toggleSave(post.postId),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: muted.withOpacity(0.3)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        'Comments',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              commentsAsync.when(
                loading: () => const SliverToBoxAdapter(
                    child: Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingWidget(),
                )),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorStateWidget(
                    message: e.toString(),
                    onRetry: () =>
                        ref.invalidate(commentsProvider(post.postId)),
                  ),
                ),
                data: (comments) => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final c = comments[i];
                      return CommentTile(
                        comment: c,
                        isOwn: c.authorId == currentUserId,
                        currentUserId: currentUserId,
                        onDelete: () => ref
                            .read(commentsProvider(post.postId).notifier)
                            .deleteComment(c.commentId),
                        onReplyTap: () => onSetReply(
                            c.commentId, c.author?.username ?? 'user'),
                      );
                    },
                    childCount: comments.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
        CommentInputBar(
          postId: post.postId,
          replyToCommentId: replyToCommentId,
          replyToUsername: replyToUsername,
          onCancelReply: onCancelReply,
        ),
      ],
    );
  }
}

class _AuthorRow extends StatelessWidget {
  final PostModel post;
  final Color muted;

  const _AuthorRow({required this.post, required this.muted});

  @override
  Widget build(BuildContext context) {
    final username = post.authorUsername ?? 'Unknown';
    return Row(
      children: [
        UserAvatar(
          imageUrl: post.authorAvatarUrl,
          username: username,
          radius: 20,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.profile,
            arguments: ProfileArgs(userId: post.authorId),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          username,
          style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final LikeState likeState;
  final PostModel post;
  final Color muted;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final VoidCallback onSave;

  const _StatsRow({
    required this.likeState,
    required this.post,
    required this.muted,
    required this.onLike,
    required this.onDislike,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Stat(
          icon: likeState.isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          count: likeState.likes,
          color: likeState.isLiked ? AppColors.like : muted,
          onTap: onLike,
        ),
        _Stat(
          icon: Icons.thumb_down_outlined,
          count: likeState.dislikes,
          color: likeState.isDisliked ? AppColors.dislike : muted,
          onTap: onDislike,
        ),
        _Stat(
          icon: Icons.chat_bubble_outline_rounded,
          count: post.commentsCount,
          color: muted,
        ),
        _Stat(
          icon: post.isSaved
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          count: post.saves,
          color: post.isSaved ? AppColors.primary : muted,
          onTap: onSave,
        ),
        _Stat(
          icon: Icons.share_outlined,
          count: post.shares,
          color: muted,
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback? onTap;

  const _Stat(
      {required this.icon,
      required this.count,
      required this.color,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                '$count',
                style: GoogleFonts.inter(
                    fontSize: 12, color: color, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
