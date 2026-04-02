import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/wavelength/providers/wavelength_providers.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/widgets/empty_state_widget.dart';
import 'package:sync/shared/widgets/error_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/post_card.dart';
import 'package:sync/shared/widgets/primary_button.dart';
import 'package:sync/shared/widgets/secondary_button.dart';

class WavelengthDetailScreen extends ConsumerStatefulWidget {
  final CommunityArgs args;
  const WavelengthDetailScreen({super.key, required this.args});

  @override
  ConsumerState<WavelengthDetailScreen> createState() =>
      _WavelengthDetailScreenState();
}

class _WavelengthDetailScreenState
    extends ConsumerState<WavelengthDetailScreen> {
  final _scrollCtrl = ScrollController();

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
      ref
          .read(wavelengthPostsProvider(widget.args.communityId).notifier)
          .loadMore();
    }
  }

  String get _id => widget.args.communityId;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(wavelengthDetailProvider(_id));
    final postsAsync = ref.watch(wavelengthPostsProvider(_id));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(wavelengthDetailProvider(_id)),
        ),
        data: (community) {
          if (community == null) {
            return const EmptyStateWidget(message: 'Wavelength not found');
          }
          return CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              _WavelengthAppBar(community: community, id: _id),
              SliverToBoxAdapter(
                child: _WavelengthInfo(community: community, id: _id),
              ),
              postsAsync.when(
                loading: () => const SliverToBoxAdapter(
                    child: Padding(
                  padding: EdgeInsets.all(32),
                  child: LoadingWidget(),
                )),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorStateWidget(message: e.toString()),
                ),
                data: (posts) => posts.isEmpty
                    ? const SliverFillRemaining(
                        child: EmptyStateWidget(
                          message: 'No posts in this wavelength yet',
                          icon: Icons.article_outlined,
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => PostCard(
                            post: posts[i],
                            onTap: () => Navigator.pushNamed(
                              ctx,
                              AppRoutes.postDetail,
                              arguments: PostArgs(postId: posts[i].postId),
                            ),
                          ),
                          childCount: posts.length,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WavelengthAppBar extends StatelessWidget {
  final CommunityModel community;
  final String id;
  const _WavelengthAppBar({required this.community, required this.id});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
          ),
          child: Center(
            child: Text(
              community.name.isNotEmpty ? community.name[0].toUpperCase() : 'W',
              style: GoogleFonts.nunito(
                fontSize: 72,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          ),
        ),
        title: Text(
          community.name,
          style: GoogleFonts.nunito(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
      ),
    );
  }
}

class _WavelengthInfo extends ConsumerWidget {
  final CommunityModel community;
  final String id;
  const _WavelengthInfo({required this.community, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (community.description.isNotEmpty)
            Text(community.description,
                style: GoogleFonts.inter(fontSize: 14, height: 1.5)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.people_outline_rounded, size: 16, color: muted),
              const SizedBox(width: 4),
              Text('${community.membersCount} members',
                  style: GoogleFonts.inter(fontSize: 13, color: muted)),
              const SizedBox(width: 16),
              Icon(Icons.article_outlined, size: 16, color: muted),
              const SizedBox(width: 4),
              Text('${community.postsCount} posts',
                  style: GoogleFonts.inter(fontSize: 13, color: muted)),
            ],
          ),
          if (community.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: community.tags
                  .map((tag) => Chip(
                        label: Text(tag,
                            style: GoogleFonts.inter(
                                fontSize: 12, fontWeight: FontWeight.w500)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          community.isJoined
              ? SecondaryButton(
                  label: 'Leave Wavelength',
                  onPressed: () =>
                      ref.read(wavelengthDetailProvider(id).notifier).leave(),
                )
              : PrimaryButton(
                  label: 'Join Wavelength',
                  onPressed: () =>
                      ref.read(wavelengthDetailProvider(id).notifier).join(),
                ),
          const Divider(height: 24),
          Text(
            'Posts',
            style:
                GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
