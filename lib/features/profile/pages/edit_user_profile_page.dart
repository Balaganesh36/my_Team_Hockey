import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';

class EditUserProfilePage extends StatefulWidget {
  const EditUserProfilePage({super.key});

  @override
  State<EditUserProfilePage> createState() => _EditUserProfilePageState();
}

class _EditUserProfilePageState extends State<EditUserProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _contactCtrl;
  String? _localAvatarPath;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = AppStateScope.of(context).profile;
      _nameCtrl = TextEditingController(text: p.name);
      _contactCtrl = TextEditingController(text: p.contact);
      _localAvatarPath = p.localAvatarPath;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _localAvatarPath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image picker unavailable.')),
        );
      }
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    AppHaptics.medium();
    appState.updateUserProfile(
      appState.profile.copyWith(
        name: _nameCtrl.text.trim(),
        contact: _contactCtrl.text.trim(),
        localAvatarPath: _localAvatarPath,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved locally.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppStateScope.of(context).profile;
    final ImageProvider avatar =
        _localAvatarPath != null && File(_localAvatarPath!).existsSync()
            ? FileImage(File(_localAvatarPath!))
            : AssetImage(profile.defaultAvatarAsset);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentWhite,
                          width: 1.6,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: EditorialHockeyImage(
                        image: avatar,
                        showBottomScrim: false,
                      ),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: AppColors.accentWhite,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 16,
                        color: AppColors.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Tap to choose photo',
                style: AppTextStyles.bodySmall(),
              ),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'User Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contactCtrl,
              decoration: const InputDecoration(
                labelText: 'Email or Contact Placeholder *',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Contact info is required'
                  : null,
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: SecondaryActionButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryActionButton(
                    label: 'Save Profile',
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
