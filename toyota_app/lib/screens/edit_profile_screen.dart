import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_back_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppState>().profile;
    _nameController.text = profile.name;
    _phoneController.text = profile.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 75,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _photoBytes = bytes);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppState>().updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      photoBytes: _photoBytes,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('edit_profile_saved'))),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final existingPhoto = context.watch<AppState>().profile.photoBytes;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(context.tr('edit_profile_title')),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Center(
                child: _AvatarPicker(
                  bytes: _photoBytes ?? existingPhoto,
                  onTap: _pickPhoto,
                ),
              ),
              const SizedBox(height: 28),
              _ProfileTextField(
                controller: _nameController,
                label: context.tr('edit_profile_name_label'),
                icon: HugeIcons.strokeRoundedUser,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return context.tr('edit_profile_name_required');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _ProfileTextField(
                controller: _phoneController,
                label: context.tr('edit_profile_phone_label'),
                icon: HugeIcons.strokeRoundedCall,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return context.tr('edit_profile_phone_required');
                  final digits = value.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 7) return context.tr('edit_profile_phone_too_short');
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    elevation: 0,
                  ),
                  child: Text(context.tr('save')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular, unlike the vehicle photo picker's landscape banner — a face
/// crops naturally to a circle, where a car photo would just lose its
/// edges.
class _AvatarPicker extends StatelessWidget {
  final Uint8List? bytes;
  final VoidCallback onTap;

  const _AvatarPicker({required this.bytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 108,
                height: 108,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.divider),
                ),
                child: bytes == null
                    ? Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: AppColors.textSecondary,
                          size: 36,
                        ),
                      )
                    : Image.memory(bytes!, fit: BoxFit.cover),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedPencilEdit01,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('edit_profile_photo_add'),
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Same filled, rounded field style as Add Vehicle's fields — kept as its
/// own private copy rather than a shared import since the two screens
/// don't otherwise share code and this is the only overlap.
class _ProfileTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final dynamic icon;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final String? Function(String?) validator;

  const _ProfileTextField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: textCapitalization,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      cursorColor: AppColors.primaryBlue,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(color: AppColors.primaryBlue),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(14),
          child: HugeIcon(icon: icon, color: AppColors.textSecondary, size: 20),
        ),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
      ),
      validator: validator,
    );
  }
}
