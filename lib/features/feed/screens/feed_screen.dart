import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/feed/providers/feed_notifier.dart';
import 'package:sync/shared/models/post_model.dart';
import 'package:sync/shared/widgets/empty_state_widget.dart';
import 'package:sync/shared/widgets/error_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/post_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scrollCtrl = ScrollController();
  String? _selectedWavelength; // null = All

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final feedAsync = ref.watch(feedProvider);
    final wavelengths = user?.joinedWavelengths ?? [];

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(feedProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          _FeedAppBar(),
          if (wavelengths.isNotEmpty)
            SliverToBoxAdapter(
              child: _WavelengthChips(
                wavelengths: wavelengths,
                selected: _selectedWavelength,
                onSelected: (id) {
                  setState(() => _selectedWavelength = id);
                  ref.read(feedProvider.notifier).filterByWavelength(id);
                },
              ),
            ),
          feedAsync.when(
            loading: () => const SliverFillRemaining(
              child: LoadingWidget(),
            ),
            error: (e, _) => SliverFillRemaining(
              child: ErrorStateWidget(
                message: e.toString(),
                onRetry: () => ref.read(feedProvider.notifier).refresh(),
              ),
            ),
            data: (posts) => posts.isEmpty
                ? const SliverFillRemaining(
                    child: EmptyStateWidget(
                      message:
                          'No posts yet.\nJoin some wavelengths to see content!',
                      icon: Icons.waves_rounded,
                    ),
                  )
                : _PostList(posts: posts),
          ),
        ],
      ),
    );
  }
}

class _FeedAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0.5,
      title: Text(
        'Sync',
        style: GoogleFonts.nunito(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {},
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}

class _WavelengthChips extends StatelessWidget {
  final List<String> wavelengths;
  final String? selected;
  final void Function(String?) onSelected;

  const _WavelengthChips({
    required this.wavelengths,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          _Chip(
            label: 'All',
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          ...wavelengths.map((id) => _Chip(
                label: id,
                selected: selected == id,
                onTap: () => onSelected(id),
              )),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : (Theme.of(context).brightness == Brightness.dark
                      ? AppColors.borderDark
                      : AppColors.borderLight),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }
}

class _PostList extends ConsumerWidget {
  final List<PostModel> posts;
  const _PostList({required this.posts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) {
          final post = posts[i];
          return PostCard(
            post: post,
            onTap: () => Navigator.pushNamed(
              ctx,
              AppRoutes.postDetail,
              arguments: PostArgs(postId: post.postId),
            ),
            onLike: () => ref
                .read(feedProvider.notifier)
                .refresh(), // simplified — LikeNotifier handles on detail
            onComment: () => Navigator.pushNamed(
              ctx,
              AppRoutes.postDetail,
              arguments: PostArgs(postId: post.postId),
            ),
            onAuthorTap: () => Navigator.pushNamed(
              ctx,
              AppRoutes.profile,
              arguments: ProfileArgs(userId: post.authorId),
            ),
          );
        },
        childCount: posts.length,
      ),
    );
  }
}
