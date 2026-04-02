import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/features/post/data/post_repository.dart';
import 'package:sync/shared/widgets/app_text_field.dart';
import 'package:sync/shared/widgets/primary_button.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  final EditPostArgs args;
  const EditPostScreen({super.key, required this.args});

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  late final TextEditingController _ctrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.args.currentContent);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final content = _ctrl.text.trim();
    if (content.isEmpty) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(postRepositoryProvider)
          .editPost(widget.args.postId, content: content);
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Post',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              AppTextField(
                controller: _ctrl,
                hintText: 'Post content...',
                maxLines: 8,
                maxLength: 2200,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Save Changes',
                onPressed: _save,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
