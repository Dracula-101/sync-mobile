import 'package:flutter/material.dart';
import 'package:sync/features/auth/screens/splash_screen.dart';
import 'package:sync/features/auth/screens/login_screen.dart';
import 'package:sync/features/auth/screens/register_screen.dart';
import 'package:sync/features/auth/screens/forgot_password_screen.dart';
import 'package:sync/features/post/screens/post_detail_screen.dart';
import 'package:sync/features/post/screens/create_post_screen.dart';
import 'package:sync/features/post/screens/edit_post_screen.dart';
import 'package:sync/features/profile/screens/profile_screen.dart';
import 'package:sync/features/profile/screens/edit_profile_screen.dart';
import 'package:sync/features/wavelength/screens/wavelength_detail_screen.dart';
import 'package:sync/features/wavelength/screens/create_wavelength_screen.dart';
import 'package:sync/app.dart';

// Typed route argument classes
class PostArgs {
  final String postId;
  final String? heroTag;
  const PostArgs({required this.postId, this.heroTag});
}

class ProfileArgs {
  final String userId;
  final bool isOwnProfile;
  const ProfileArgs({required this.userId, this.isOwnProfile = false});
}

class CommunityArgs {
  final String communityId;
  const CommunityArgs({required this.communityId});
}

class EditPostArgs {
  final String postId;
  final String currentContent;
  const EditPostArgs({required this.postId, required this.currentContent});
}

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String feed = '/feed';
  static const String postDetail = '/post-detail';
  static const String createPost = '/create-post';
  static const String editPost = '/edit-post';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String wavelengthDetail = '/wavelength-detail';
  static const String createWavelength = '/create-wavelength';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        feed: (_) => const MainShell(),
        postDetail: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as PostArgs;
          return PostDetailScreen(args: args);
        },
        createPost: (_) => const CreatePostScreen(),
        editPost: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as EditPostArgs;
          return EditPostScreen(args: args);
        },
        profile: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as ProfileArgs;
          return ProfileScreen(args: args);
        },
        editProfile: (_) => const EditProfileScreen(),
        wavelengthDetail: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as CommunityArgs;
          return WavelengthDetailScreen(args: args);
        },
        createWavelength: (_) => const CreateWavelengthScreen(),
      };
}
