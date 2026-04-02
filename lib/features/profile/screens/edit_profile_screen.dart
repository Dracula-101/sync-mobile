import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/profile/providers/profile_providers.dart';
import 'package:sync/shared/widgets/app_text_field.dart';
import 'package:sync/shared/widgets/primary_button.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _bioCtrl = TextEditingController();
  File? _profilePhoto;
  File? _backgroundPhoto;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    _bioCtrl.text = user?.bio ?? '';
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isProfile) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        if (isProfile) {
          _profilePhoto = File(picked.path);
        } else {
          _backgroundPhoto = File(picked.path);
        }
      });
    }
  }

  Future<void> _save() async {
    final success = await ref.read(editProfileProvider.notifier).updateProfile(
          bio: _bioCtrl.text.trim(),
          profilePhoto: _profilePhoto,
          backgroundPhoto: _backgroundPhoto,
        );
    if (success && mounted) {
      Navigator.pop(context);
    } else {
      final error = ref.read(editProfileProvider).error;
      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(error.message), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final editState = ref.watch(editProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner photo
              GestureDetector(
                onTap: () => _pick(false),
                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                    image: _backgroundPhoto != null
                        ? DecorationImage(
                            image: FileImage(_backgroundPhoto!),
                            fit: BoxFit.cover)
                        : (user?.avatar.background?.url != null
                            ? DecorationImage(
                                image:
                                    NetworkImage(user!.avatar.background!.url),
                                fit: BoxFit.cover)
                            : null),
                  ),
                  child: _backgroundPhoto == null &&
                          user?.avatar.background == null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  color: AppColors.mutedLight),
                              const SizedBox(height: 4),
                              Text('Cover photo',
                                  style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppColors.mutedLight)),
                            ],
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              // Avatar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _pick(true),
                    child: Stack(
                      children: [
                        UserAvatar(
                          imageUrl: _profilePhoto != null
                              ? null
                              : user?.avatar.profile?.url,
                          username: user?.username,
                          radius: 36,
                        ),
                        if (_profilePhoto != null)
                          ClipOval(
                            child: Image.file(
                              _profilePhoto!,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_rounded,
                                size: 12, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    user?.username ?? '',
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _bioCtrl,
                labelText: 'Bio',
                hintText: 'Tell us about yourself...',
                maxLines: 3,
                maxLength: 160,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Save Changes',
                onPressed: _save,
                isLoading: editState.loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
