import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_theme.dart';
import 'package:sync/features/feed/screens/feed_screen.dart';
import 'package:sync/features/post/screens/create_post_screen.dart';
import 'package:sync/features/profile/screens/profile_screen.dart';
import 'package:sync/features/search/screens/search_screen.dart';
import 'package:sync/features/settings/providers/settings_notifier.dart';
import 'package:sync/features/settings/screens/settings_screen.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final navigatorKey = ref.watch(navigatorKeyProvider);

    return MaterialApp(
      title: 'Sync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      navigatorKey: navigatorKey,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}

// Main shell with 5-tab bottom nav
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  final _screens = const [
    FeedScreen(),
    SearchScreen(),
    CreatePostScreen(),
    _ProfileTab(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1A1A24) : const Color(0xFFF7F7FB);
    final primary = const Color(0xFF5C4EFA);
    final muted = isDark ? const Color(0xFF6B6B80) : const Color(0xFF8E8EA0);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF2A2A38) : const Color(0xFFE5E5EF),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                _NavItem(
                  index: 0,
                  currentIndex: _currentIndex,
                  activeIcon: Icons.home_rounded,
                  inactiveIcon: Icons.home_outlined,
                  primary: primary,
                  muted: muted,
                  onTap: (i) => setState(() => _currentIndex = i),
                ),
                _NavItem(
                  index: 1,
                  currentIndex: _currentIndex,
                  activeIcon: Icons.search_rounded,
                  inactiveIcon: Icons.search_outlined,
                  primary: primary,
                  muted: muted,
                  onTap: (i) => setState(() => _currentIndex = i),
                ),
                _NavItem(
                  index: 2,
                  currentIndex: _currentIndex,
                  activeIcon: Icons.add_circle_rounded,
                  inactiveIcon: Icons.add_circle_outline_rounded,
                  primary: primary,
                  muted: muted,
                  onTap: (i) => setState(() => _currentIndex = i),
                ),
                _NavItem(
                  index: 3,
                  currentIndex: _currentIndex,
                  activeIcon: Icons.person_rounded,
                  inactiveIcon: Icons.person_outline_rounded,
                  primary: primary,
                  muted: muted,
                  onTap: (i) => setState(() => _currentIndex = i),
                ),
                _NavItem(
                  index: 4,
                  currentIndex: _currentIndex,
                  activeIcon: Icons.settings_rounded,
                  inactiveIcon: Icons.settings_outlined,
                  primary: primary,
                  muted: muted,
                  onTap: (i) => setState(() => _currentIndex = i),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color primary;
  final Color muted;
  final void Function(int) onTap;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.primary,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Icon(
          isActive ? activeIcon : inactiveIcon,
          color: isActive ? primary : muted,
          size: 26,
        ),
      ),
    );
  }
}

// Profile tab resolves own userId from authProvider
class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) return const SizedBox.shrink();
    return ProfileScreen(
      args: ProfileArgs(userId: user.userId, isOwnProfile: true),
    );
  }
}
