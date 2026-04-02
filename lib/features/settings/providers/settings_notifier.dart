import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';

// 'light', 'dark', 'system'
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final storage = ref.read(storageServiceProvider);
    final saved = storage.getTheme();
    return _fromString(saved);
  }

  Future<void> setTheme(ThemeMode mode) async {
    final storage = ref.read(storageServiceProvider);
    await storage.setTheme(_toString(mode));
    state = mode;
  }

  String _toString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _fromString(String? s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

class SettingsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> logout(BuildContext context) async {
    await ref.read(authProvider.notifier).logout();
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, void>(SettingsNotifier.new);
