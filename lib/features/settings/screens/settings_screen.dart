import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/settings/providers/settings_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        children: [
          _SectionHeader(title: 'Appearance', muted: muted),
          _ThemeSection(themeMode: themeMode, ref: ref),
          const Divider(height: 1),
          _SectionHeader(title: 'Account', muted: muted),
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text('Edit Profile',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.chevron_right_rounded, size: 20),
            onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: Text('Change Password',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.chevron_right_rounded, size: 20),
            onTap: () => _showChangePasswordPlaceholder(context),
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'About', muted: muted),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text('App Version',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
            trailing: Text('1.0.0',
                style: GoogleFonts.inter(color: muted, fontSize: 13)),
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Danger Zone', muted: muted),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            title: Text(
              'Log Out',
              style: GoogleFonts.inter(
                  color: AppColors.error, fontWeight: FontWeight.w500),
            ),
            onTap: () => _confirmLogout(context, ref),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showChangePasswordPlaceholder(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Change Password',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        content: Text(
          'Password change flow coming soon.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Log Out',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to log out?',
            style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(settingsProvider.notifier).logout(context);
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (_) => false);
              }
            },
            child: Text('Log Out',
                style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color muted;

  const _SectionHeader({required this.title, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: muted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _ThemeSection extends StatelessWidget {
  final ThemeMode themeMode;
  final WidgetRef ref;

  const _ThemeSection({required this.themeMode, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<ThemeMode>(
        segments: [
          ButtonSegment(
            value: ThemeMode.light,
            icon: const Icon(Icons.light_mode_outlined, size: 18),
            label: Text('Light', style: GoogleFonts.inter(fontSize: 13)),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            icon: const Icon(Icons.brightness_auto_outlined, size: 18),
            label: Text('System', style: GoogleFonts.inter(fontSize: 13)),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: const Icon(Icons.dark_mode_outlined, size: 18),
            label: Text('Dark', style: GoogleFonts.inter(fontSize: 13)),
          ),
        ],
        selected: {themeMode},
        onSelectionChanged: (s) =>
            ref.read(themeProvider.notifier).setTheme(s.first),
        style: ButtonStyle(
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return null;
          }),
        ),
      ),
    );
  }
}
