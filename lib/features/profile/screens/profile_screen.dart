import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/profile/providers/profile_providers.dart';
import 'package:sync/shared/models/comment_model.dart';
import 'package:sync/shared/widgets/empty_state_widget.dart';
import 'package:sync/shared/widgets/error_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/post_card.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  final ProfileArgs args;
  const ProfileScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ownUser = ref.watch(authProvider);
    final isOwn =
        args.isOwnProfile || (ownUser != null && ownUser.userId == args.userId);

    if (isOwn && ownUser != null) {
      return _ProfileView(
        userId: args.userId,
        displayName: ownUser.username,
        bio: ownUser.bio,
        avatarUrl: ownUser.avatar.profile?.url,
        bannerUrl: ownUser.avatar.background?.url,
        followers: ownUser.followers,
        follows: ownUser.follows,
        synergyTotal: ownUser.synergy.total,
        isOwn: true,
        isFollowing: false,
        isBlocked: false,
      );
    }

    final profileAsync = ref.watch(profileProvider(args.userId));
    return profileAsync.when(
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (e, _) => Scaffold(
        body: ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(profileProvider(args.userId)),
        ),
      ),
      data: (user) {
        if (user == null) {
          return const Scaffold(
              body: EmptyStateWidget(message: 'User not found'));
        }
        return _ProfileView(
          userId: args.userId,
          displayName: user.username,
          bio: null,
          avatarUrl: user.avatar,
          bannerUrl: user.background,
          followers: 0,
          follows: 0,
          synergyTotal: 0,
          isOwn: false,
          isFollowing: user.isFollowing,
          isBlocked: user.isBlocked,
        );
      },
    );
  }
}

class _ProfileView extends ConsumerStatefulWidget {
  final String userId;
  final String displayName;
  final String? bio;
  final String? avatarUrl;
  final String? bannerUrl;
  final int followers;
  final int follows;
  final int synergyTotal;
  final bool isOwn;
  final bool isFollowing;
  final bool isBlocked;

  const _ProfileView({
    required this.userId,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    this.bannerUrl,
    required this.followers,
    required this.follows,
    required this.synergyTotal,
    required this.isOwn,
    required this.isFollowing,
    required this.isBlocked,
  });

  @override
  ConsumerState<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<_ProfileView>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    const expandedHeight = 230.0;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: expandedHeight,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            actions: [
              if (widget.isOwn)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.editProfile),
                )
              else
                _OtherProfileActions(userId: widget.userId),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _ProfileHeader(
                avatarUrl: widget.avatarUrl,
                bannerUrl: widget.bannerUrl,
                displayName: widget.displayName,
                bio: widget.bio,
                followers: widget.followers,
                follows: widget.follows,
                synergyTotal: widget.synergyTotal,
                muted: muted,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              labelColor: AppColors.primary,
              unselectedLabelColor: muted,
              indicatorColor: AppColors.primary,
              labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Posts'),
                Tab(text: 'Comments'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _PostsTab(userId: widget.userId),
            _CommentsTab(userId: widget.userId),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String? avatarUrl;
  final String? bannerUrl;
  final String displayName;
  final String? bio;
  final int followers;
  final int follows;
  final int synergyTotal;
  final Color muted;

  const _ProfileHeader({
    this.avatarUrl,
    this.bannerUrl,
    required this.displayName,
    this.bio,
    required this.followers,
    required this.follows,
    required this.synergyTotal,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 110,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              bannerUrl != null
                  ? CachedNetworkImage(
                      imageUrl: bannerUrl!,
                      width: double.infinity,
                      height: 90,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 90,
                      color: AppColors.primary.withOpacity(0.15),
                    ),
              Positioned(
                bottom: 0,
                left: 16,
                child: UserAvatar(
                  imageUrl: avatarUrl,
                  username: displayName,
                  radius: 32,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    displayName,
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (synergyTotal > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '⚡ $synergyTotal',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (bio != null && bio!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(bio!,
                    style: GoogleFonts.inter(fontSize: 13, color: muted)),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  _StatChip(label: 'Followers', value: followers),
                  const SizedBox(width: 20),
                  _StatChip(label: 'Following', value: follows),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$value ',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          TextSpan(
            text: label,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtherProfileActions extends ConsumerWidget {
  final String userId;
  const _OtherProfileActions({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider(userId));
    final user = profileAsync.value;
    if (user == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        user.isFollowing
            ? TextButton(
                onPressed: () =>
                    ref.read(profileProvider(userId).notifier).unfollow(),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: Text('Following',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              )
            : ElevatedButton(
                onPressed: () =>
                    ref.read(profileProvider(userId).notifier).follow(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  minimumSize: Size.zero,
                ),
                child: Text('Follow',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              ),
        PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'block') {
              ref.read(profileProvider(userId).notifier).block();
            } else if (v == 'unblock') {
              ref.read(profileProvider(userId).notifier).unblock();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: user.isBlocked ? 'unblock' : 'block',
              child: Text(
                user.isBlocked ? 'Unblock' : 'Block',
                style: GoogleFonts.inter(
                    color: user.isBlocked ? null : AppColors.error),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PostsTab extends ConsumerWidget {
  final String userId;
  const _PostsTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(userPostsProvider(userId));
    return postsAsync.when(
      loading: () => const LoadingWidget(),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(userPostsProvider(userId)),
      ),
      data: (posts) => posts.isEmpty
          ? const EmptyStateWidget(
              message: 'No posts yet', icon: Icons.article_outlined)
          : ListView.builder(
              itemCount: posts.length,
              itemBuilder: (ctx, i) => PostCard(
                post: posts[i],
                onTap: () => Navigator.pushNamed(
                  ctx,
                  AppRoutes.postDetail,
                  arguments: PostArgs(postId: posts[i].postId),
                ),
              ),
            ),
    );
  }
}

class _CommentsTab extends ConsumerWidget {
  final String userId;
  const _CommentsTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commentsAsync = ref.watch(userCommentsProvider(userId));
    return commentsAsync.when(
      loading: () => const LoadingWidget(),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(userCommentsProvider(userId)),
      ),
      data: (comments) => comments.isEmpty
          ? const EmptyStateWidget(
              message: 'No comments yet',
              icon: Icons.chat_bubble_outline_rounded)
          : ListView.builder(
              itemCount: comments.length,
              itemBuilder: (ctx, i) => _CommentItem(comment: comments[i]),
            ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  final CommentModel comment;
  const _CommentItem({required this.comment});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(comment.content,
              style: GoogleFonts.inter(fontSize: 14, height: 1.5)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.favorite_border_rounded, size: 13, color: muted),
              const SizedBox(width: 3),
              Text('${comment.likes}',
                  style: GoogleFonts.inter(fontSize: 11, color: muted)),
              const SizedBox(width: 12),
              Text(comment.createdAt.toLocal().toString().substring(0, 10),
                  style: GoogleFonts.inter(fontSize: 11, color: muted)),
            ],
          ),
          const Divider(height: 16),
        ],
      ),
    );
  }
}
