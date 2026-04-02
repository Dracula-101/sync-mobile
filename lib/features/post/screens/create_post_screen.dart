import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/auth/providers/auth_notifier.dart';
import 'package:sync/features/post/providers/post_providers.dart';
import 'package:sync/shared/widgets/user_avatar.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentCtrl = TextEditingController();
  final List<File> _media = [];
  String? _selectedCommunityId;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() {
        _media.addAll(picked.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) return;

    final success = await ref.read(createPostProvider.notifier).createPost(
          content: content,
          media: _media.isEmpty ? null : _media,
          communityId: _selectedCommunityId,
        );

    if (success && mounted) {
      Navigator.pop(context);
    } else {
      final error = ref.read(createPostProvider).error;
      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final createState = ref.watch(createPostProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    final hasContent = _contentCtrl.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'New Post',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: hasContent && !createState.loading ? _submit : null,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                disabledBackgroundColor: AppColors.primary.withOpacity(0.4),
              ),
              child: createState.loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text('Post',
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UserAvatar(
                          imageUrl: user?.avatar.profile?.url,
                          username: user?.username,
                          radius: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _contentCtrl,
                            maxLines: null,
                            maxLength: 2200,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: "What's on your mind?",
                              hintStyle:
                                  GoogleFonts.inter(color: muted, fontSize: 16),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              counterStyle:
                                  GoogleFonts.inter(fontSize: 11, color: muted),
                              filled: false,
                            ),
                            style: GoogleFonts.inter(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    if (_media.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _MediaGrid(
                        media: _media,
                        onRemove: (i) => setState(() => _media.removeAt(i)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _BottomBar(
              onPickMedia: _pickMedia,
              wavelengths: user?.joinedWavelengths ?? [],
              selectedId: _selectedCommunityId,
              onWavelengthSelected: (id) =>
                  setState(() => _selectedCommunityId = id),
              muted: muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  final List<File> media;
  final void Function(int) onRemove;

  const _MediaGrid({required this.media, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: media.asMap().entries.map((e) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child:
                  Image.file(e.value, width: 90, height: 90, fit: BoxFit.cover),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => onRemove(e.key),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(3),
                  child: const Icon(Icons.close_rounded,
                      size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onPickMedia;
  final List<String> wavelengths;
  final String? selectedId;
  final void Function(String?) onWavelengthSelected;
  final Color muted;

  const _BottomBar({
    required this.onPickMedia,
    required this.wavelengths,
    this.selectedId,
    required this.onWavelengthSelected,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: border, width: 0.5)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPickMedia,
            icon: Icon(Icons.image_outlined, color: muted),
            tooltip: 'Add media',
          ),
          if (wavelengths.isNotEmpty) ...[
            const SizedBox(width: 4),
            DropdownButton<String?>(
              value: selectedId,
              hint: Text('Wavelength',
                  style: GoogleFonts.inter(fontSize: 13, color: muted)),
              underline: const SizedBox.shrink(),
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: muted, size: 18),
              onChanged: onWavelengthSelected,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('No wavelength',
                      style: GoogleFonts.inter(fontSize: 13)),
                ),
                ...wavelengths.map(
                  (id) => DropdownMenuItem<String?>(
                    value: id,
                    child: Text(id, style: GoogleFonts.inter(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
