import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/vehicle_catalog_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_back_button.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _plateController = TextEditingController();
  final _brandFocusNode = FocusNode();
  final _modelFocusNode = FocusNode();
  Uint8List? _photoBytes;

  List<String> _brandOptions = [];
  List<String> _modelOptions = [];
  String? _modelsLoadedForBrand;

  @override
  void initState() {
    super.initState();
    _loadBrands();
    _brandController.addListener(_onBrandTextChanged);
  }

  Future<void> _loadBrands() async {
    final brands = await VehicleCatalogService.instance.fetchMakes();
    if (!mounted) return;
    setState(() => _brandOptions = brands);
  }

  // Also picks up a brand the user typed out fully without tapping a
  // suggestion — the fields stay free text, so selection isn't the only way
  // to land on a valid brand.
  void _onBrandTextChanged() {
    final typed = _brandController.text.trim();
    if (typed.isEmpty || typed == _modelsLoadedForBrand) return;
    final match = _brandOptions.firstWhere(
      (b) => b.toLowerCase() == typed.toLowerCase(),
      orElse: () => '',
    );
    if (match.isNotEmpty) _loadModelsForBrand(match);
  }

  Future<void> _loadModelsForBrand(String brand) async {
    final previousBrand = _modelsLoadedForBrand;
    _modelsLoadedForBrand = brand;
    final models = await VehicleCatalogService.instance.fetchModels(brand);
    if (!mounted) return;
    setState(() {
      _modelOptions = models;
      // Switching to a different brand invalidates whatever model was
      // typed for the old one; the initial load has no previous brand to
      // compare against, so it leaves a pre-filled model alone.
      if (previousBrand != null && previousBrand != brand) {
        _modelController.clear();
      }
    });
  }

  @override
  void dispose() {
    _brandController.removeListener(_onBrandTextChanged);
    _brandController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    _brandFocusNode.dispose();
    _modelFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    // Downsized and compressed on the way in, not after — this is the size
    // that ends up base64-encoded straight onto the Firestore document, so
    // it has to stay well under Firestore's ~1MB field limit.
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 70,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _photoBytes = bytes);
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _PhotoSourceTile(
              icon: HugeIcons.strokeRoundedCamera01,
              label: context.tr('vehicle_photo_source_camera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.camera);
              },
            ),
            _PhotoSourceTile(
              icon: HugeIcons.strokeRoundedImage02,
              label: context.tr('vehicle_photo_source_gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            if (_photoBytes != null)
              _PhotoSourceTile(
                icon: HugeIcons.strokeRoundedDelete02,
                label: context.tr('vehicle_photo_remove'),
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() => _photoBytes = null);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final name = '${_brandController.text.trim()} ${_modelController.text.trim()}'.trim();
    context.read<AppState>().addUserVehicle(
      UserVehicle(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        plate: _plateController.text.trim().toUpperCase(),
        imageBase64: _photoBytes == null ? null : base64Encode(_photoBytes!),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(context.tr('add_vehicle')),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              _PhotoPicker(bytes: _photoBytes, onTap: _showPhotoSourceSheet),
              const SizedBox(height: 28),
              _AutocompleteField(
                controller: _brandController,
                focusNode: _brandFocusNode,
                label: context.tr('vehicle_name_label'),
                icon: HugeIcons.strokeRoundedCar02,
                textCapitalization: TextCapitalization.words,
                options: _brandOptions,
                onSelected: _loadModelsForBrand,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return context.tr('vehicle_name_required');
                  if (value.length < 2) return context.tr('vehicle_name_too_short');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _AutocompleteField(
                controller: _modelController,
                focusNode: _modelFocusNode,
                label: context.tr('vehicle_model_label'),
                icon: HugeIcons.strokeRoundedTag01,
                textCapitalization: TextCapitalization.words,
                options: _modelOptions,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return context.tr('vehicle_model_required');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _VehicleTextField(
                controller: _plateController,
                label: context.tr('vehicle_plate_label'),
                icon: HugeIcons.strokeRoundedDashboardSquare01,
                textCapitalization: TextCapitalization.characters,
                maxLength: 10,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return context.tr('vehicle_plate_required');
                  if (value.length < 4) return context.tr('vehicle_plate_too_short');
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

class _PhotoPicker extends StatelessWidget {
  final Uint8List? bytes;
  final VoidCallback onTap;

  const _PhotoPicker({required this.bytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          // Full-width and landscape-height rather than a small circle — a
          // circular crop chops the sides off a car photo, which is always
          // wider than it is tall.
          Container(
            width: double.infinity,
            height: 170,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.divider),
            ),
            child: bytes == null
                ? Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedCar05,
                      color: AppColors.textSecondary,
                      size: 40,
                    ),
                  )
                : Image.memory(bytes!, width: double.infinity, fit: BoxFit.cover),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedCamera01,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
          if (bytes == null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Center(
                child: Text(
                  context.tr('vehicle_photo_add'),
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoSourceTile extends StatelessWidget {
  final dynamic icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _PhotoSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: HugeIcon(icon: icon, color: color ?? AppColors.primaryBlue, size: 22),
      title: Text(
        label,
        style: TextStyle(
          color: color ?? AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Filled, rounded decoration matching the app's card surfaces — the stock
/// [TextFormField]'s outlined/floating-label look (Material's default)
/// doesn't read well against this screen's dark, card-based design. Shared
/// by [_VehicleTextField] and [_AutocompleteField] so both fields match.
InputDecoration _vehicleFieldDecoration({required String label, required dynamic icon}) {
  return InputDecoration(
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
  );
}

class _VehicleTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final dynamic icon;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final String? Function(String?) validator;

  const _VehicleTextField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
      // Length is already enforced by maxLength itself; the default "n/10"
      // counter would just be visual noise this design doesn't have
      // anywhere else.
      buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      cursorColor: AppColors.primaryBlue,
      decoration: _vehicleFieldDecoration(label: label, icon: icon),
      validator: validator,
    );
  }
}

/// A text field with a suggestion dropdown drawn from [options] (vehicle
/// brands/models fetched from NHTSA — see [VehicleCatalogService]), while
/// staying fully free-typable: picking a suggestion is a shortcut, not a
/// requirement, since the catalog can't know every make/model a user might
/// actually type.
class _AutocompleteField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final dynamic icon;
  final TextCapitalization textCapitalization;
  final List<String> options;
  final ValueChanged<String>? onSelected;
  final String? Function(String?) validator;

  const _AutocompleteField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.icon,
    required this.options,
    required this.validator,
    this.onSelected,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: controller,
      focusNode: focusNode,
      optionsBuilder: (value) {
        if (value.text.trim().isEmpty) return const Iterable<String>.empty();
        final query = value.text.trim().toLowerCase();
        return options.where((o) => o.toLowerCase().contains(query)).take(30);
      },
      onSelected: onSelected,
      fieldViewBuilder: (context, fieldController, fieldFocusNode, onFieldSubmitted) {
        return TextFormField(
          controller: fieldController,
          focusNode: fieldFocusNode,
          textCapitalization: textCapitalization,
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          cursorColor: AppColors.primaryBlue,
          decoration: _vehicleFieldDecoration(label: label, icon: icon),
          validator: validator,
        );
      },
      optionsViewBuilder: (context, onSelectedOption, resultOptions) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: AppColors.card,
            elevation: 6,
            shadowColor: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                shrinkWrap: true,
                itemCount: resultOptions.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 16, endIndent: 16),
                itemBuilder: (context, i) {
                  final option = resultOptions.elementAt(i);
                  return InkWell(
                    onTap: () => onSelectedOption(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Text(
                        option,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
