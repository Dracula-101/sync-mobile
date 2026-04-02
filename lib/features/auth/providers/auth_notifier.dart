import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/features/auth/data/auth_repository.dart';
import 'package:sync/shared/models/user_model.dart';

class AuthNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() => null;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final user = await repo.login(email: email, password: password);
    state = user;
  }

  Future<void> signup({
    required String email,
    required String password,
    required String username,
    File? profilePhoto,
    File? backgroundPhoto,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final user = await repo.signup(
      email: email,
      password: password,
      username: username,
      profilePhoto: profilePhoto,
      backgroundPhoto: backgroundPhoto,
    );
    state = user;
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = null;
  }

  Future<bool> tryRestoreSession() async {
    final storage = ref.read(storageServiceProvider);
    if (!storage.isTokenValid()) return false;
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.getMe();
      state = user;
      return true;
    } catch (_) {
      await storage.clearTokens();
      return false;
    }
  }

  void setUser(UserModel user) => state = user;
}

final authProvider =
    NotifierProvider<AuthNotifier, UserModel?>(AuthNotifier.new);
