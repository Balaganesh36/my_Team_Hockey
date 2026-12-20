import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/tournament_model.dart';

class SubmitTournamentPage extends StatefulWidget {
  const SubmitTournamentPage({super.key});

  @override
  State<SubmitTournamentPage> createState() => _SubmitTournamentPageState();
}

class _SubmitTournamentPageState extends State<SubmitTournamentPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _organiserCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _regLinkCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _teamsCountCtrl = TextEditingController(text: '8');
  final _startDateCtrl = TextEditingController(
    text: DateTime.now()
        .add(const Duration(days: 7))
        .toIso8601String()
        .substring(0, 10),
  );
  final _endDateCtrl = TextEditingController(
    text: DateTime.now()
        .add(const Duration(days: 10))
        .toIso8601String()
        .substring(0, 10),
  );

  String _category = AppConstants.tournamentCategories.first;
  String _posterAsset = AppConstants.tournamentPosterAssets.first;
  String? _localPosterPath;
  String? _matchPosterPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _organiserCtrl.dispose();
    _contactCtrl.dispose();
    _regLinkCtrl.dispose();
    _venueCtrl.dispose();
    _locationCtrl.dispose();
    _teamsCountCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickGalleryImage(
    ValueChanged<String> onPicked, {
    required String unavailableMessage,
  }) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => onPicked(picked.path));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(unavailableMessage)),
        );
      }
    }
  }

  Future<void> _pickPosterImage() => _pickGalleryImage(
        (path) => _localPosterPath = path,
        unavailableMessage:
            'Gallery picker unavailable; use bundled posters below.',
      );

  Future<void> _pickMatchPosterImage() => _pickGalleryImage(
        (path) => _matchPosterPath = path,
        unavailableMessage:
            'Gallery picker unavailable; optional match poster skipped.',
      );

  Future<void> _pickDate(TextEditingController ctrl) async {
    final initial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => ctrl.text = picked.toIso8601String().substring(0, 10));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required tournament fields.'),
        ),
      );
      return;
    }

    final appState = AppStateScope.of(context);
    AppHaptics.medium();

    final count = int.tryParse(_teamsCountCtrl.text.trim()) ?? 8;
    final regLink = _regLinkCtrl.text.trim();
    final model = TournamentModel(
      id: 'TRN-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      posterAsset: _posterAsset,
      localPosterPath: _localPosterPath,
      matchPosterPath: _matchPosterPath,
      organiserName: _organiserCtrl.text.trim(),
      contactInfo: _contactCtrl.text.trim(),
      registrationLink: regLink.isEmpty ? null : regLink,
      venue: _venueCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      startDate: _startDateCtrl.text.trim(),
      endDate: _endDateCtrl.text.trim(),
      category: _category,
      participatingTeamsCount: count,
      participatingTeams: const [],
      approvalStatus: TournamentApprovalStatus.pending,
      submittedByUser: true,
    );

    appState.submitTournament(model);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Tournament submitted! Status: Pending admin review.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Submit Tournament')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            AppCard(
              color: AppColors.secondarySurface,
              padding: const EdgeInsets.all(14),
              child: Text(
                'Submitted tournaments enter Pending Review and can be approved or rejected in the Admin Interface (local demo workflow).',
                style: AppTextStyles.bodySmall(color: AppColors.primaryText),
              ),
            ),
            const SizedBox(height: 18),

            Text('TOURNAMENT POSTER', style: AppTextStyles.label()),
            const SizedBox(height: 8),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppConstants.tournamentPosterAssets.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  if (idx == 0) {
                    return GestureDetector(
                      onTap: _pickPosterImage,
                      child: Container(
                        width: 96,
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _localPosterPath != null
                                ? AppColors.accentWhite
                                : AppColors.border,
                          ),
                        ),
                        child: _localPosterPath != null &&
                                File(_localPosterPath!).existsSync()
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: EditorialHockeyImage(
                                  image: FileImage(File(_localPosterPath!)),
                                  showBottomScrim: false,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: AppColors.accentWhite,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Upload',
                                    style: AppTextStyles.bodySmall(
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    );
                  }
                  final asset = AppConstants.tournamentPosterAssets[idx - 1];
                  final selected =
                      _localPosterPath == null && _posterAsset == asset;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _localPosterPath = null;
                      _posterAsset = asset;
                    }),
                    child: Container(
                      width: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              selected ? AppColors.accentWhite : AppColors.border,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: EditorialHockeyImage(
                        image: AssetImage(asset),
                        showBottomScrim: false,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            TextFormField(
              controller: _nameCtrl,
              decoration:
                  const InputDecoration(labelText: 'Tournament Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Tournament Description *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            Text('MATCH LEVEL / CATEGORY *', style: AppTextStyles.label()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.tournamentCategories.map((c) {
                final selected = _category == c;
                return ChoiceChip(
                  label: Text(c),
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
                  onSelected: (_) => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _teamsCountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of Participating Teams *',
              ),
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                if (n == null || n < 2 || n > 64) {
                  return 'Enter 2 - 64 teams';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _venueCtrl,
              decoration: const InputDecoration(labelText: 'Venue *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Location / City *',
                hintText: 'e.g. Coimbatore, Tamil Nadu',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                'Coimbatore, Tamil Nadu',
                'Erode, Tamil Nadu',
                'Salem, Tamil Nadu',
                'Madurai, Tamil Nadu',
                'Chennai, Tamil Nadu',
              ].map((loc) {
                return ActionChip(
                  label: Text(
                    loc,
                    style: AppTextStyles.bodySmall(
                      color: AppColors.primaryText,
                    ),
                  ),
                  backgroundColor: AppColors.secondarySurface,
                  side: const BorderSide(color: AppColors.border),
                  onPressed: () => setState(() => _locationCtrl.text = loc),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _startDateCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(_startDateCtrl),
                    decoration: const InputDecoration(labelText: 'Start Date *'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _endDateCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(_endDateCtrl),
                    decoration: const InputDecoration(labelText: 'End Date *'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _organiserCtrl,
              decoration: const InputDecoration(labelText: 'Organiser Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _contactCtrl,
              decoration: const InputDecoration(
                labelText: 'Contact Information *',
                hintText: 'Phone number or email',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _regLinkCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Registration Link (Optional)',
                hintText: 'https://example.com/register',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            const SizedBox(height: 18),

            Text('MATCH POSTER (OPTIONAL)', style: AppTextStyles.label()),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.all(14),
              borderColor: _matchPosterPath != null
                  ? AppColors.accentWhite.withValues(alpha: 0.7)
                  : AppColors.border,
              child: _matchPosterPath != null &&
                      File(_matchPosterPath!).existsSync()
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: EditorialHockeyImage(
                              image: FileImage(File(_matchPosterPath!)),
                              showBottomScrim: false,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: AppColors.accentWhite,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Match poster attached',
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.primaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: _pickMatchPosterImage,
                              child: const Text('Change'),
                            ),
                            IconButton(
                              tooltip: 'Remove match poster',
                              onPressed: () =>
                                  setState(() => _matchPosterPath = null),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _pickMatchPosterImage,
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBackground,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.accentWhite,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Upload Match Poster (Optional)',
                                  style: AppTextStyles.titleMedium(),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Add fixture schedule or match banner',
                                  style: AppTextStyles.bodySmall(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              'Upload',
                              style: AppTextStyles.bodySmall(
                                color: AppColors.accentWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),

            PrimaryActionButton(
              label: 'Submit Tournament for Review',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
