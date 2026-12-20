import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/player_model.dart';

class EditPlayerProfilePage extends StatefulWidget {
  final String playerId;

  const EditPlayerProfilePage({super.key, required this.playerId});

  @override
  State<EditPlayerProfilePage> createState() => _EditPlayerProfilePageState();
}

class _EditPlayerProfilePageState extends State<EditPlayerProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _jerseyCtrl;
  late final TextEditingController _teamCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _bioCtrl;

  String _position = 'Midfielder';
  String _playingHand = 'Right';
  String? _localImagePath;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = AppStateScope.of(context).playerById(widget.playerId);
      _nameCtrl = TextEditingController(text: p?.name ?? '');
      _jerseyCtrl = TextEditingController(text: '${p?.jerseyNumber ?? 10}');
      _teamCtrl = TextEditingController(text: p?.teamName ?? '');
      _locationCtrl = TextEditingController(text: p?.location ?? '');
      _ageCtrl = TextEditingController(text: '${p?.age ?? 20}');
      _heightCtrl = TextEditingController(text: p?.height ?? '176 cm');
      _expCtrl = TextEditingController(text: p?.experience ?? '');
      _bioCtrl = TextEditingController(text: p?.biography ?? '');
      if (p != null) {
        if (AppConstants.positions.contains(p.position)) {
          _position = p.position;
        }
        if (AppConstants.playingHands.contains(p.playingHand)) {
          _playingHand = p.playingHand;
        }
        _localImagePath = p.localImagePath;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _jerseyCtrl.dispose();
    _teamCtrl.dispose();
    _locationCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _expCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _localImagePath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open image picker on this device.'),
          ),
        );
      }
    }
  }

  void _save(PlayerModel original) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before saving.'),
        ),
      );
      return;
    }

    final updated = original.copyWith(
      name: _nameCtrl.text.trim(),
      jerseyNumber: int.parse(_jerseyCtrl.text.trim()),
      position: _position,
      teamName: _teamCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      age: int.parse(_ageCtrl.text.trim()),
      height: _heightCtrl.text.trim(),
      playingHand: _playingHand,
      experience: _expCtrl.text.trim(),
      biography: _bioCtrl.text.trim(),
      localImagePath: _localImagePath,
    );

    AppStateScope.of(context).updatePlayer(updated);
    AppHaptics.medium();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${updated.name} profile updated.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final player = AppStateScope.of(context).playerById(widget.playerId);
    if (player == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Edit Player')),
        body: const Center(
          child: ErrorStateWidget(message: 'Player record could not be loaded.'),
        ),
      );
    }

    final ImageProvider photo =
        _localImagePath != null && File(_localImagePath!).existsSync()
            ? FileImage(File(_localImagePath!))
            : AssetImage(player.imageAsset);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Edit Player Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentWhite,
                          width: 1.8,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: EditorialHockeyImage(
                        image: photo,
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
                'Tap photo to update locally',
                style: AppTextStyles.bodySmall(),
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Player Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _jerseyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Jersey # *'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 1 || n > 99) return '1 - 99';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age *'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 10 || n > 65) return '10 - 65';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text('PLAYING POSITION', style: AppTextStyles.label()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.positions.map((pos) {
                final selected = _position == pos;
                return ChoiceChip(
                  label: Text(pos),
                  selected: selected,
                  selectedColor: AppColors.accentWhite,
                  backgroundColor: AppColors.secondarySurface,
                  side: BorderSide(
                    color: selected ? AppColors.accentWhite : AppColors.border,
                  ),
                  labelStyle: AppTextStyles.bodySmall(
                    color:
                        selected ? AppColors.onAccent : AppColors.primaryText,
                  ).copyWith(fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _position = pos),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _teamCtrl,
              decoration: const InputDecoration(labelText: 'Team Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Team is required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(labelText: 'Location *'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Location is required'
                  : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _heightCtrl,
                    decoration: const InputDecoration(labelText: 'Height *'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _playingHand,
                    dropdownColor: AppColors.secondarySurface,
                    decoration:
                        const InputDecoration(labelText: 'Playing Hand'),
                    items: AppConstants.playingHands
                        .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _playingHand = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _expCtrl,
              decoration: const InputDecoration(labelText: 'Experience *'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Experience is required'
                  : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _bioCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Biography'),
            ),
            const SizedBox(height: 24),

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
                    label: 'Save Changes',
                    onPressed: () => _save(player),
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
