import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/routes/app_routes.dart';
import 'package:sync/core/theme/app_colors.dart';
import 'package:sync/core/utils/validators.dart';
import 'package:sync/features/wavelength/providers/wavelength_providers.dart';
import 'package:sync/shared/widgets/app_text_field.dart';
import 'package:sync/shared/widgets/primary_button.dart';

const _kPredefinedTags = [
  'Technology',
  'Music',
  'Art',
  'Sports',
  'Gaming',
  'Science',
  'Politics',
  'Books',
  'Movies',
  'Food',
  'Travel',
  'Health',
];

class CreateWavelengthScreen extends ConsumerStatefulWidget {
  const CreateWavelengthScreen({super.key});

  @override
  ConsumerState<CreateWavelengthScreen> createState() =>
      _CreateWavelengthScreenState();
}

class _CreateWavelengthScreenState
    extends ConsumerState<CreateWavelengthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final Set<String> _selectedTags = {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final community =
        await ref.read(createWavelengthProvider.notifier).createWavelength(
              name: _nameCtrl.text.trim(),
              description: _descCtrl.text.trim(),
              tagIds: _selectedTags.toList(),
            );

    if (community != null && mounted) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.wavelengthDetail,
        arguments: CommunityArgs(communityId: community.communityId),
      );
    } else {
      final error = ref.read(createWavelengthProvider).error;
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
    final createState = ref.watch(createWavelengthProvider);
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Wavelength',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _nameCtrl,
                  labelText: 'Wavelength Name',
                  hintText: 'e.g. Indie Music Lovers',
                  validator: (v) => Validators.required(v, 'Name'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descCtrl,
                  labelText: 'Description',
                  hintText: 'What is this wavelength about?',
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 20),
                Text(
                  'Tags',
                  style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w500, color: muted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kPredefinedTags.map((tag) {
                    final selected = _selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: selected,
                      onSelected: (v) => setState(() {
                        if (v) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      }),
                      selectedColor: AppColors.primary.withOpacity(0.15),
                      checkmarkColor: AppColors.primary,
                      labelStyle: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected ? AppColors.primary : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Create Wavelength',
                  onPressed: _submit,
                  isLoading: createState.loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
