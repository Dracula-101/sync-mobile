import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/validators.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/shared/widgets/app_text_field.dart';
import 'package:sync/shared/widgets/primary_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  File? _profilePhoto;
  File? _backgroundPhoto;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isProfile) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).signup(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            username: _usernameCtrl.text.trim(),
            profilePhoto: _profilePhoto,
            backgroundPhoto: _backgroundPhoto,
          );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.feed, (_) => false);
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Account',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photos row
                Row(
                  children: [
                    _PhotoPicker(
                      label: 'Profile Photo',
                      file: _profilePhoto,
                      isCircle: true,
                      onTap: () => _pickImage(true),
                      surface: surface,
                      border: border,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PhotoPicker(
                        label: 'Cover Photo',
                        file: _backgroundPhoto,
                        isCircle: false,
                        onTap: () => _pickImage(false),
                        surface: surface,
                        border: border,
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _usernameCtrl,
                  labelText: 'Username',
                  hintText: 'cooluser42',
                  validator: Validators.username,
                  textInputAction: TextInputAction.next,
                ).animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailCtrl,
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  textInputAction: TextInputAction.next,
                ).animate(delay: 150.ms).fadeIn(),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordCtrl,
                  labelText: 'Password',
                  hintText: '••••••••',
                  obscureText: _obscure,
                  validator: Validators.password,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ).animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmCtrl,
                  labelText: 'Confirm Password',
                  hintText: '••••••••',
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      Validators.confirmPassword(v, _passwordCtrl.text),
                ).animate(delay: 250.ms).fadeIn(),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Create Account',
                  onPressed: _submit,
                  isLoading: _loading,
                ).animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Already have an account? Sign In',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  final String label;
  final File? file;
  final bool isCircle;
  final VoidCallback onTap;
  final Color surface;
  final Color border;

  const _PhotoPicker({
    required this.label,
    this.file,
    required this.isCircle,
    required this.onTap,
    required this.surface,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final size = isCircle ? 80.0 : 120.0;
    final height = isCircle ? 80.0 : 70.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isCircle ? size : null,
        height: height,
        decoration: BoxDecoration(
          color: surface,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(isCircle ? 50 : 12),
          image: file != null
              ? DecorationImage(
                  image: FileImage(file!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: file == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      color: AppColors.mutedLight, size: 22),
                  const SizedBox(height: 4),
                  Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 10, color: AppColors.mutedLight),
                      textAlign: TextAlign.center),
                ],
              )
            : null,
      ),
    );
  }
}
