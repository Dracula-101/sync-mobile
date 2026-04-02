import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/comment/providers/comment_providers.dart';

class CommentInputBar extends ConsumerStatefulWidget {
  final String postId;
  final String? replyToCommentId;
  final String? replyToUsername;
  final VoidCallback? onCancelReply;

  const CommentInputBar({
    super.key,
    required this.postId,
    this.replyToCommentId,
    this.replyToUsername,
    this.onCancelReply,
  });

  @override
  ConsumerState<CommentInputBar> createState() => _CommentInputBarState();
}

class _CommentInputBarState extends ConsumerState<CommentInputBar> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      if (widget.replyToCommentId != null) {
        await ref
            .read(repliesProvider((
              postId: widget.postId,
              commentId: widget.replyToCommentId!
            )).notifier)
            .addReply(text);
        widget.onCancelReply?.call();
      } else {
        await ref
            .read(commentsProvider(widget.postId).notifier)
            .addComment(text);
      }
      _ctrl.clear();
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      color: surface,
      padding: EdgeInsets.only(
        left: 12,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 8 : 16,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.replyToUsername != null)
              Row(
                children: [
                  Text(
                    'Replying to @${widget.replyToUsername}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: widget.onCancelReply,
                    child: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.primary),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            if (widget.replyToUsername != null) const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: widget.replyToCommentId != null
                          ? 'Write a reply...'
                          : 'Write a comment...',
                      hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight),
                      filled: true,
                      fillColor: surface,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                            color: AppColors.primary, width: 1.5),
                      ),
                    ),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                ),
                const SizedBox(width: 6),
                _sending
                    ? const SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: AppColors.primary),
                      )
                    : IconButton(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded,
                            color: AppColors.primary),
                        iconSize: 22,
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
