import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/date_formatter.dart';
import 'package:sync/features/comment/providers/comment_providers.dart';
import 'package:sync/features/comment/widgets/reply_tile.dart';
import 'package:sync/shared/models/comment_model.dart';
import 'package:sync/shared/widgets/error_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class CommentTile extends ConsumerStatefulWidget {
  final CommentModel comment;
  final bool isOwn;
  final String currentUserId;
  final VoidCallback? onDelete;
  final VoidCallback? onReplyTap;

  const CommentTile({
    super.key,
    required this.comment,
    required this.isOwn,
    required this.currentUserId,
    this.onDelete,
    this.onReplyTap,
  });

  @override
  ConsumerState<CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends ConsumerState<CommentTile> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final username = widget.comment.author?.username ?? 'Unknown';
    final avatarUrl = widget.comment.author?.avatar;

    return GestureDetector(
      onLongPress: widget.isOwn ? () => _showDeleteSheet(context) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserAvatar(imageUrl: avatarUrl, username: username, radius: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            username,
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: onSurface,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            DateFormatter.timeAgo(widget.comment.createdAt),
                            style:
                                GoogleFonts.inter(fontSize: 11, color: muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.comment.content,
                        style: GoogleFonts.inter(
                            fontSize: 14, color: onSurface, height: 1.45),
                      ),
                      const SizedBox(height: 6),
                      _ActionRow(
                        comment: widget.comment,
                        muted: muted,
                        showReplies: _showReplies,
                        onReplyTap: widget.onReplyTap,
                        onToggleReplies: widget.comment.repliesCount > 0
                            ? () => setState(() => _showReplies = !_showReplies)
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_showReplies)
              _RepliesSection(
                postId: widget.comment.postId,
                commentId: widget.comment.commentId,
                currentUserId: widget.currentUserId,
              ),
            const SizedBox(height: 4),
            Divider(
                height: 1,
                color: isDark ? AppColors.borderDark : AppColors.borderLight),
          ],
        ),
      ),
    );
  }

  void _showDeleteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: Text('Delete comment',
                  style: GoogleFonts.inter(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                widget.onDelete?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final CommentModel comment;
  final Color muted;
  final bool showReplies;
  final VoidCallback? onReplyTap;
  final VoidCallback? onToggleReplies;

  const _ActionRow({
    required this.comment,
    required this.muted,
    required this.showReplies,
    this.onReplyTap,
    this.onToggleReplies,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          icon: comment.isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          label: comment.likes > 0 ? '${comment.likes}' : 'Like',
          color: comment.isLiked ? AppColors.like : muted,
        ),
        const SizedBox(width: 14),
        GestureDetector(
          onTap: onReplyTap,
          child: _Chip(icon: Icons.reply_rounded, label: 'Reply', color: muted),
        ),
        if (comment.repliesCount > 0) ...[
          const SizedBox(width: 14),
          GestureDetector(
            onTap: onToggleReplies,
            child: _Chip(
              icon: showReplies
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              label: '${comment.repliesCount} replies',
              color: AppColors.primary,
            ),
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Chip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 12, color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _RepliesSection extends ConsumerWidget {
  final String postId;
  final String commentId;
  final String currentUserId;

  const _RepliesSection({
    required this.postId,
    required this.commentId,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repliesAsync =
        ref.watch(repliesProvider((postId: postId, commentId: commentId)));
    return repliesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(8),
        child: LoadingWidget(),
      ),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(
            repliesProvider((postId: postId, commentId: commentId))),
      ),
      data: (replies) => Column(
        children: replies
            .map((r) => ReplyTile(
                  reply: r,
                  isOwn: r.authorId == currentUserId,
                ))
            .toList(),
      ),
    );
  }
}
