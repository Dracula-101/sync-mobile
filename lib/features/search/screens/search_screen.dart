import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/search/providers/search_notifier.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/user_search_result.dart';
import 'package:sync/shared/widgets/empty_state_widget.dart';
import 'package:sync/shared/widgets/loading_widget.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _queryCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _queryCtrl,
                  onChanged: (v) =>
                      ref.read(searchProvider.notifier).onQueryChanged(v),
                  decoration: InputDecoration(
                    hintText: 'Search users, wavelengths...',
                    hintStyle: GoogleFonts.inter(color: muted, fontSize: 14),
                    prefixIcon:
                        Icon(Icons.search_rounded, color: muted, size: 20),
                    suffixIcon: _queryCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close_rounded,
                                color: muted, size: 18),
                            onPressed: () {
                              _queryCtrl.clear();
                              ref.read(searchProvider.notifier).clearSearch();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: surface,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: border)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: border)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.primary, width: 1.5)),
                  ),
                ),
              ),
              TabBar(
                controller: _tabCtrl,
                labelColor: AppColors.primary,
                unselectedLabelColor: muted,
                indicatorColor: AppColors.primary,
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(text: 'Users'),
                  Tab(text: 'Wavelengths'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _UsersTab(onProfileNavigate: (userId) {
            Navigator.pushNamed(context, AppRoutes.profile,
                arguments: ProfileArgs(userId: userId));
          }),
          _WavelengthsTab(onCommunityNavigate: (communityId) {
            Navigator.pushNamed(context, AppRoutes.wavelengthDetail,
                arguments: CommunityArgs(communityId: communityId));
          }),
        ],
      ),
    );
  }
}

class _UsersTab extends ConsumerWidget {
  final void Function(String) onProfileNavigate;
  const _UsersTab({required this.onProfileNavigate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchProvider);

    if (state.usersLoading) return const LoadingWidget();
    if (!state.isSearching) {
      return const EmptyStateWidget(
        message: 'Search for users by username or email',
        icon: Icons.person_search_outlined,
      );
    }
    if (state.users.isEmpty) {
      return const EmptyStateWidget(
          message: 'No users found', icon: Icons.person_off_outlined);
    }

    return ListView.builder(
      itemCount: state.users.length,
      itemBuilder: (ctx, i) => _UserTile(
        user: state.users[i],
        onTap: () => onProfileNavigate(state.users[i].userId),
      ),
    );
  }
}

class _UserTile extends ConsumerStatefulWidget {
  final UserSearchResult user;
  final VoidCallback onTap;
  const _UserTile({required this.user, required this.onTap});

  @override
  ConsumerState<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends ConsumerState<_UserTile> {
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.user.isFollowing;
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return ListTile(
      leading: UserAvatar(
          imageUrl: widget.user.avatar,
          username: widget.user.username,
          radius: 22),
      title: Text(
        widget.user.username,
        style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        widget.user.email,
        style: GoogleFonts.inter(fontSize: 12, color: muted),
      ),
      onTap: widget.onTap,
      trailing: _isFollowing
          ? OutlinedButton(
              onPressed: () => setState(() => _isFollowing = false),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Following',
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w500)),
            )
          : ElevatedButton(
              onPressed: () => setState(() => _isFollowing = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                elevation: 0,
              ),
              child: Text('Follow',
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w500)),
            ),
    );
  }
}

class _WavelengthsTab extends ConsumerWidget {
  final void Function(String) onCommunityNavigate;
  const _WavelengthsTab({required this.onCommunityNavigate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchProvider);

    if (state.wavelengthsLoading) return const LoadingWidget();
    if (state.wavelengths.isEmpty) {
      return const EmptyStateWidget(
          message: 'No wavelengths found', icon: Icons.waves_outlined);
    }

    return ListView.builder(
      itemCount: state.wavelengths.length,
      itemBuilder: (ctx, i) => _WavelengthTile(
        community: state.wavelengths[i],
        onTap: () => onCommunityNavigate(state.wavelengths[i].communityId),
      ),
    );
  }
}

class _WavelengthTile extends StatefulWidget {
  final CommunityModel community;
  final VoidCallback onTap;
  const _WavelengthTile({required this.community, required this.onTap});

  @override
  State<_WavelengthTile> createState() => _WavelengthTileState();
}

class _WavelengthTileState extends State<_WavelengthTile> {
  late bool _isJoined;

  @override
  void initState() {
    super.initState();
    _isJoined = widget.community.isJoined;
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withOpacity(0.12),
        child: Text(
          widget.community.name.isNotEmpty
              ? widget.community.name[0].toUpperCase()
              : 'W',
          style: GoogleFonts.nunito(
              color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(
        widget.community.name,
        style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${widget.community.membersCount} members',
        style: GoogleFonts.inter(fontSize: 12, color: muted),
      ),
      onTap: widget.onTap,
      trailing: _isJoined
          ? OutlinedButton(
              onPressed: () => setState(() => _isJoined = false),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Joined',
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w500)),
            )
          : ElevatedButton(
              onPressed: () => setState(() => _isJoined = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                elevation: 0,
              ),
              child: Text('Join',
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w500)),
            ),
    );
  }
}
