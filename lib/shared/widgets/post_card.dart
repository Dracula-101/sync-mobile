import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/date_formatter.dart';
import 'package:sync/shared/models/post_model.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final String? authorUsername;
  final String? authorAvatarUrl;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onDislike;
  final VoidCallback? onComment;
  final VoidCallback? onSave;
  final VoidCallback? onShare;
  final VoidCallback? onAuthorTap;

  const PostCard({
    super.key,
    required this.post,
    this.authorUsername,
    this.authorAvatarUrl,
    this.onTap,
    this.onLike,
    this.onDislike,
    this.onComment,
    this.onSave,
    this.onShare,
    this.onAuthorTap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _expanded = false;
  static const _contentPreviewLength = 200;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final username =
        widget.authorUsername ?? widget.post.authorUsername ?? 'Unknown';
    final avatarUrl = widget.authorAvatarUrl ?? widget.post.authorAvatarUrl;
    final content = widget.post.content;
    final needsExpansion = content.length > _contentPreviewLength;
    final displayContent = _expanded || !needsExpansion
        ? content
        : '${content.substring(0, _contentPreviewLength)}...';

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  UserAvatar(
                    imageUrl: avatarUrl,
                    username: username,
                    radius: 18,
                    onTap: widget.onAuthorTap,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: widget.onAuthorTap,
                          child: Text(
                            username,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: onSurface,
                            ),
                          ),
                        ),
                        Text(
                          DateFormatter.timeAgo(widget.post.createdAt),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.more_horiz_rounded, color: muted, size: 20),
                ],
              ),
            ),

            // Media
            if (widget.post.media.isNotEmpty)
              Hero(
                tag: widget.post.postId,
                child: ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: CachedNetworkImage(
                    imageUrl: widget.post.media.first,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 220,
                      color: border,
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 220,
                      color: border,
                      child: Icon(Icons.image_outlined, color: muted, size: 40),
                    ),
                  ),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayContent,
                    style: GoogleFonts.inter(
                        fontSize: 14, color: onSurface, height: 1.5),
                  ),
                  if (needsExpansion)
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Text(
                        _expanded ? 'Show less' : 'Read more',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Action row
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
              child: Row(
                children: [
                  _ActionButton(
                    icon: widget.post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    count: widget.post.likes,
                    color: widget.post.isLiked ? AppColors.like : muted,
                    onTap: widget.onLike,
                  ),
                  _ActionButton(
                    icon: Icons.thumb_down_outlined,
                    count: widget.post.dislikes,
                    color: muted,
                    onTap: widget.onDislike,
                  ),
                  _ActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    count: widget.post.commentsCount,
                    color: muted,
                    onTap: widget.onComment,
                  ),
                  _ActionButton(
                    icon: widget.post.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    count: widget.post.saves,
                    color: widget.post.isSaved ? AppColors.primary : muted,
                    onTap: widget.onSave,
                  ),
                  _ActionButton(
                    icon: Icons.share_outlined,
                    count: widget.post.shares,
                    color: muted,
                    onTap: widget.onShare,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.04, end: 0);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.count,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              if (count > 0) ...[
                const SizedBox(width: 4),
                Text(
                  _formatCount(count),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}
