import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/date_formatter.dart';
import 'package:sync/shared/models/comment_model.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class ReplyTile extends StatelessWidget {
  final CommentModel reply;
  final bool isOwn;
  final VoidCallback? onDelete;

  const ReplyTile({
    super.key,
    required this.reply,
    required this.isOwn,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final username = reply.author?.username ?? 'Unknown';
    final avatarUrl = reply.author?.avatar;

    return GestureDetector(
      onLongPress:
          isOwn && onDelete != null ? () => _showDeleteSheet(context) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 8, 12, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(imageUrl: avatarUrl, username: username, radius: 14),
            const SizedBox(width: 8),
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
                        DateFormatter.timeAgo(reply.createdAt),
                        style: GoogleFonts.inter(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    reply.content,
                    style: GoogleFonts.inter(
                        fontSize: 13, color: onSurface, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.favorite_border_rounded,
                          size: 14, color: muted),
                      const SizedBox(width: 3),
                      Text(
                        reply.likes > 0 ? '${reply.likes}' : '',
                        style: GoogleFonts.inter(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
              title: Text(
                'Delete reply',
                style: GoogleFonts.inter(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                onDelete?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
