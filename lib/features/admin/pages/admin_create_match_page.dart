import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../matches/models/match_model.dart';

class AdminCreateMatchPage extends StatefulWidget {
  const AdminCreateMatchPage({super.key});

  @override
  State<AdminCreateMatchPage> createState() => _AdminCreateMatchPageState();
}

class _AdminCreateMatchPageState extends State<AdminCreateMatchPage> {
  final _formKey = GlobalKey<FormState>();
  final _teamACtrl = TextEditingController(text: 'PPG Hockey Club');
  final _teamBCtrl = TextEditingController(text: 'Tigers HC');
  final _venueCtrl = TextEditingController(text: 'PPG Astro-Turf Arena');
  final _dateCtrl = TextEditingController(
    text: DateTime.now()
        .add(const Duration(days: 2))
        .toIso8601String()
        .substring(0, 10),
  );
  final _timeCtrl = TextEditingController(text: '04:00 PM');
  String? _selectedTournamentId;

  @override
  void dispose() {
    _teamACtrl.dispose();
    _teamBCtrl.dispose();
    _venueCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  String _codeOf(String name) {
    final clean = name.trim().toUpperCase();
    if (clean.length <= 3) return clean;
    return clean.substring(0, 3);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    final approved = appState.approvedTournaments;
    final trn = (_selectedTournamentId != null
            ? appState.tournamentById(_selectedTournamentId!)
            : null) ??
        (approved.isNotEmpty ? approved.first : null);

    AppHaptics.medium();
    final teamA = _teamACtrl.text.trim();
    final teamB = _teamBCtrl.text.trim();

    appState.createMatch(
      HockeyMatch(
        id: 'M-${DateTime.now().millisecondsSinceEpoch}',
        tournamentId: trn?.id ?? '',
        tournamentName: trn?.name ?? 'Club Fixture',
        teamA: teamA,
        teamACode: _codeOf(teamA),
        teamB: teamB,
        teamBCode: _codeOf(teamB),
        scoreA: 0,
        scoreB: 0,
        status: MatchStatus.upcoming,
        periodLabel: 'Scheduled',
        matchDate: _dateCtrl.text.trim(),
        matchTime: _timeCtrl.text.trim(),
        venue: _venueCtrl.text.trim(),
        format: '4 × 15 min',
        resultSummary: 'Scheduled • ${_timeCtrl.text.trim()}',
        events: const [],
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Match scheduled in Matches.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final approved = AppStateScope.of(context).approvedTournaments;
    _selectedTournamentId ??= approved.isNotEmpty ? approved.first.id : null;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Schedule New Match')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (approved.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: _selectedTournamentId,
                dropdownColor: AppColors.secondarySurface,
                decoration: const InputDecoration(labelText: 'Tournament'),
                items: approved
                    .map(
                      (t) => DropdownMenuItem(value: t.id, child: Text(t.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedTournamentId = v),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _teamACtrl,
              decoration: const InputDecoration(labelText: 'Team A *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _teamBCtrl,
              decoration: const InputDecoration(labelText: 'Team B *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _venueCtrl,
              decoration: const InputDecoration(labelText: 'Venue *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dateCtrl,
                    decoration: const InputDecoration(labelText: 'Date *'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _timeCtrl,
                    decoration: const InputDecoration(labelText: 'Time *'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryActionButton(label: 'Create Match', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
