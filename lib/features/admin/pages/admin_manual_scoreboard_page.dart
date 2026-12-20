import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../matches/models/match_model.dart';

class AdminManualScoreboardPage extends StatefulWidget {
  final String matchId;

  const AdminManualScoreboardPage({super.key, required this.matchId});

  @override
  State<AdminManualScoreboardPage> createState() =>
      _AdminManualScoreboardPageState();
}

class _AdminManualScoreboardPageState extends State<AdminManualScoreboardPage> {
  Future<void> _recordEventDialog(HockeyMatch match) async {
    bool isTeamA = true;
    MatchEventType selectedType = MatchEventType.goal;
    bool autoIncrementGoal = true;
    final playerCtrl = TextEditingController();
    final minuteCtrl = TextEditingController(text: "45'");
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Record Match Event', style: AppTextStyles.headlineMedium()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(match.teamACode),
                        selected: isTeamA,
                        selectedColor: AppColors.accentWhite,
                        backgroundColor: AppColors.secondarySurface,
                        side: BorderSide(
                          color: isTeamA
                              ? AppColors.accentWhite
                              : AppColors.border,
                        ),
                        labelStyle: AppTextStyles.titleMedium(
                          color: isTeamA
                              ? AppColors.onAccent
                              : AppColors.primaryText,
                        ),
                        onSelected: (_) => setDialogState(() => isTeamA = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(match.teamBCode),
                        selected: !isTeamA,
                        selectedColor: AppColors.accentWhite,
                        backgroundColor: AppColors.secondarySurface,
                        side: BorderSide(
                          color: !isTeamA
                              ? AppColors.accentWhite
                              : AppColors.border,
                        ),
                        labelStyle: AppTextStyles.titleMedium(
                          color: !isTeamA
                              ? AppColors.onAccent
                              : AppColors.primaryText,
                        ),
                        onSelected: (_) =>
                            setDialogState(() => isTeamA = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: MatchEventType.values.map((t) {
                    final active = selectedType == t;
                    return ChoiceChip(
                      label: Text(_eventLabel(t)),
                      selected: active,
                      selectedColor: AppColors.accentWhite,
                      backgroundColor: AppColors.secondarySurface,
                      side: BorderSide(
                        color: active
                            ? AppColors.accentWhite
                            : AppColors.border,
                      ),
                      labelStyle: AppTextStyles.bodySmall(
                        color: active
                            ? AppColors.onAccent
                            : AppColors.primaryText,
                      ).copyWith(fontWeight: FontWeight.w600),
                      onSelected: (_) =>
                          setDialogState(() => selectedType = t),
                    );
                  }).toList(),
                ),
                if (selectedType == MatchEventType.goal) ...[
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.accentWhite,
                    checkColor: AppColors.onAccent,
                    title: Text(
                      'Also increment scoreboard (+1)',
                      style: AppTextStyles.bodySmall(
                        color: AppColors.primaryText,
                      ),
                    ),
                    value: autoIncrementGoal,
                    onChanged: (v) => setDialogState(
                      () => autoIncrementGoal = v ?? true,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: playerCtrl,
                  decoration: const InputDecoration(labelText: 'Player Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: minuteCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Minute (e.g. 48\')'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description / Note',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add Event'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      AppHaptics.medium();
      final teamName = isTeamA ? match.teamA : match.teamB;
      final event = MatchEvent(
        id: 'EV-${DateTime.now().millisecondsSinceEpoch}',
        minute: minuteCtrl.text.trim().isEmpty ? "45'" : minuteCtrl.text.trim(),
        type: selectedType,
        teamName: teamName,
        playerName: playerCtrl.text.trim(),
        note: noteCtrl.text.trim().isEmpty
            ? '${_eventLabel(selectedType)} recorded by operator'
            : noteCtrl.text.trim(),
      );
      AppStateScope.of(context).addMatchEvent(
        matchId: match.id,
        event: event,
        incrementScore:
            selectedType == MatchEventType.goal && autoIncrementGoal,
      );
    }

    playerCtrl.dispose();
    minuteCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _editDetailsDialog(HockeyMatch match) async {
    final venueCtrl = TextEditingController(text: match.venue);
    final dateCtrl = TextEditingController(text: match.matchDate);
    final timeCtrl = TextEditingController(text: match.matchTime);
    final periodCtrl = TextEditingController(text: match.periodLabel);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Match Details', style: AppTextStyles.headlineMedium()),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: venueCtrl,
                decoration: const InputDecoration(labelText: 'Venue'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dateCtrl,
                decoration:
                    const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(labelText: 'Time'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: periodCtrl,
                decoration: const InputDecoration(
                  labelText: 'Quarter / Clock Label',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      AppStateScope.of(context).updateMatchDetails(
        matchId: match.id,
        venue: venueCtrl.text.trim(),
        matchDate: dateCtrl.text.trim(),
        matchTime: timeCtrl.text.trim(),
        periodLabel: periodCtrl.text.trim(),
      );
    }

    venueCtrl.dispose();
    dateCtrl.dispose();
    timeCtrl.dispose();
    periodCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final match = appState.matchById(widget.matchId);

    if (match == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Manual Scoreboard')),
        body: const Center(
          child: EmptyStateWidget(
            icon: Icons.sports_hockey_outlined,
            title: 'Match not found',
            subtitle: 'Select another fixture from Admin Dashboard.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Manual Scoreboard'),
        actions: [
          IconButton(
            tooltip: 'Edit match details',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editDetailsDialog(match),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Score Control Panel
          AppCard(
            borderColor: AppColors.border,
            child: Column(
              children: [
                Text(
                  match.tournamentName,
                  style: AppTextStyles.bodySmall(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ScoreAdjustColumn(
                        teamName: match.teamA,
                        code: match.teamACode,
                        score: match.scoreA,
                        onDecrement: () {
                          AppHaptics.light();
                          appState.updateMatchScore(
                            match.id,
                            match.scoreA - 1,
                            match.scoreB,
                          );
                        },
                        onIncrement: () {
                          AppHaptics.medium();
                          appState.updateMatchScore(
                            match.id,
                            match.scoreA + 1,
                            match.scoreB,
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        ':',
                        style: AppTextStyles.mono(
                          fontSize: 28,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ScoreAdjustColumn(
                        teamName: match.teamB,
                        code: match.teamBCode,
                        score: match.scoreB,
                        onDecrement: () {
                          AppHaptics.light();
                          appState.updateMatchScore(
                            match.id,
                            match.scoreA,
                            match.scoreB - 1,
                          );
                        },
                        onIncrement: () {
                          AppHaptics.medium();
                          appState.updateMatchScore(
                            match.id,
                            match.scoreA,
                            match.scoreB + 1,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Match Status Switcher
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MATCH STATUS', style: AppTextStyles.label()),
                const SizedBox(height: 10),
                Row(
                  children: MatchStatus.values.map((st) {
                    final active = match.status == st;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: st == MatchStatus.values.last ? 0 : 8,
                        ),
                        child: ChoiceChip(
                          label: Text(st.name.toUpperCase()),
                          selected: active,
                          selectedColor: AppColors.accentWhite,
                          backgroundColor: AppColors.secondarySurface,
                          side: BorderSide(
                            color: active
                                ? AppColors.accentWhite
                                : AppColors.border,
                          ),
                          labelStyle: AppTextStyles.label(
                            color: active
                                ? AppColors.onAccent
                                : AppColors.primaryText,
                          ).copyWith(fontSize: 10),
                          onSelected: (_) {
                            AppHaptics.selection();
                            appState.updateMatchStatus(match.id, st);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Record Event Action
          PrimaryActionButton(
            label: 'Record Goal / PC / Card Event',
            icon: Icons.add_circle_outline_rounded,
            onPressed: () => _recordEventDialog(match),
          ),
          const SizedBox(height: 20),

          // Event Management List
          Text(
            'MATCH TIMELINE EVENTS (${match.events.length})',
            style: AppTextStyles.label(),
          ),
          const SizedBox(height: 10),
          if (match.events.isEmpty)
            const EmptyStateWidget(
              icon: Icons.timeline_rounded,
              title: 'No events logged',
              subtitle: 'Tap the button above to record goals, penalty corners, or cards.',
            )
          else
            ...match.events.map(
              (ev) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Text(
                        ev.minute,
                        style: AppTextStyles.mono(
                          fontSize: 12.5,
                          color: AppColors.accentWhite,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_eventLabel(ev.type)} • ${ev.teamName}',
                              style: AppTextStyles.titleMedium(),
                            ),
                            if (ev.playerName.isNotEmpty)
                              Text(
                                ev.playerName,
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.primaryText,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove event',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 19,
                        ),
                        onPressed: () =>
                            appState.removeMatchEvent(match.id, ev.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _eventLabel(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return 'Goal';
      case MatchEventType.penaltyCorner:
        return 'Penalty Corner';
      case MatchEventType.greenCard:
        return 'Green Card';
      case MatchEventType.yellowCard:
        return 'Yellow Card';
      case MatchEventType.redCard:
        return 'Red Card';
    }
  }
}

class _ScoreAdjustColumn extends StatelessWidget {
  final String teamName;
  final String code;
  final int score;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _ScoreAdjustColumn({
    required this.teamName,
    required this.code,
    required this.score,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TeamCrest(teamName: teamName, codeOverride: code, size: 44),
        const SizedBox(height: 6),
        Text(
          teamName,
          style: AppTextStyles.bodySmall(color: AppColors.primaryText),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            '$score',
            key: ValueKey('${code}_$score'),
            style: AppTextStyles.scoreboard(
              fontSize: 36,
              color: AppColors.accentWhite,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: onDecrement,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryBackground,
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(Icons.remove_rounded, size: 18),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: onIncrement,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                foregroundColor: AppColors.primaryButtonText,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
            ),
          ],
        ),
      ],
    );
  }
}
