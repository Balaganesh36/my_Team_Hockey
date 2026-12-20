import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/ai_coach/data/mock_ai_coach_service.dart';
import '../../features/ai_coach/models/ai_coach_models.dart';
import '../../features/matches/data/mock_matches.dart';
import '../../features/matches/models/match_model.dart';
import '../../features/players/data/mock_players.dart';
import '../../features/players/models/player_model.dart';
import '../../features/profile/models/user_profile_model.dart';
import '../../features/tournaments/data/mock_tournaments.dart';
import '../../features/tournaments/models/tournament_model.dart';
import '../utils/date_formatters.dart';

class AppState extends ChangeNotifier {
  static const _kProfileKey = 'fh_profile_v2';
  static const _kPlayersKey = 'fh_players_v2';
  static const _kMatchesKey = 'fh_matches_v2';
  static const _kTournamentsKey = 'fh_tournaments_v2';
  static const _kConversationsKey = 'fh_ai_convs_v2';

  final AICoachService aiCoachService;
  SharedPreferences? _prefs;
  int _selectedNavIndex = 0;

  UserProfileModel _profile = UserProfileModel.initial();
  List<PlayerModel> _players =
      List<PlayerModel>.from(MockPlayersRepository.initialPlayers);
  List<HockeyMatch> _matches = MockMatchesRepository.initialMatches();
  List<TournamentModel> _tournaments =
      MockTournamentsRepository.initialTournaments();
  List<AIConversation> _conversations = [];
  String _activeConversationId = '';

  AppState({AICoachService? coachService})
      : aiCoachService = coachService ?? const MockAICoachService() {
    final initialConv = _createBlankConversation();
    _conversations = [initialConv];
    _activeConversationId = initialConv.id;
  }

  int get selectedNavIndex => _selectedNavIndex;
  UserProfileModel get profile => _profile;
  List<PlayerModel> get players => List.unmodifiable(_players);
  List<HockeyMatch> get matches => List.unmodifiable(_matches);
  List<TournamentModel> get tournaments => List.unmodifiable(_tournaments);
  List<AIConversation> get conversations => List.unmodifiable(_conversations);

  List<PlayerModel> get favouritePlayers =>
      _players.where((p) => p.isFavourite).toList();

  List<String> get availableTeams {
    final set = <String>{};
    for (final p in _players) {
      set.add(p.teamName);
    }
    return set.toList()..sort();
  }

  List<TournamentModel> get approvedTournaments => _tournaments
      .where((t) => t.approvalStatus == TournamentApprovalStatus.approved)
      .toList();

  List<TournamentModel> get pendingTournaments => _tournaments
      .where((t) => t.approvalStatus == TournamentApprovalStatus.pending)
      .toList();

  List<TournamentModel> get rejectedTournaments => _tournaments
      .where((t) => t.approvalStatus == TournamentApprovalStatus.rejected)
      .toList();

  List<TournamentModel> get submittedTournaments =>
      _tournaments.where((t) => t.submittedByUser).toList();

  AIConversation get activeConversation {
    if (_conversations.isEmpty) {
      final conv = _createBlankConversation();
      _conversations = [conv];
      _activeConversationId = conv.id;
    }
    return _conversations.firstWhere(
      (c) => c.id == _activeConversationId,
      orElse: () => _conversations.first,
    );
  }

  AIConversation _createBlankConversation() {
    return AIConversation(
      id: 'CONV-${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Hockey Coaching Chat',
      updatedAt: DateFormatters.formatTime(DateTime.now()),
      messages: const [],
    );
  }

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _restoreFromPrefs();
    } catch (_) {
      // Safe fallback for environments without SharedPreferences plugin
    }
    notifyListeners();
  }

  void _restoreFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    final profRaw = prefs.getString(_kProfileKey);
    if (profRaw != null) {
      try {
        _profile = UserProfileModel.fromJson(
          jsonDecode(profRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final playersRaw = prefs.getString(_kPlayersKey);
    if (playersRaw != null) {
      try {
        final decoded = jsonDecode(playersRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _players = decoded
              .map((e) => PlayerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }

    final matchesRaw = prefs.getString(_kMatchesKey);
    if (matchesRaw != null) {
      try {
        final decoded = jsonDecode(matchesRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _matches = decoded
              .map((e) => HockeyMatch.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }

    final trnRaw = prefs.getString(_kTournamentsKey);
    if (trnRaw != null) {
      try {
        final decoded = jsonDecode(trnRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _tournaments = decoded
              .map((e) => TournamentModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }

    final convRaw = prefs.getString(_kConversationsKey);
    if (convRaw != null) {
      try {
        final decoded = jsonDecode(convRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _conversations = decoded
              .map((e) => AIConversation.fromJson(e as Map<String, dynamic>))
              .toList();
          _activeConversationId = _conversations.first.id;
        }
      } catch (_) {}
    }
  }

  Future<void> _saveJson(String key, Object value) async {
    try {
      await _prefs?.setString(key, jsonEncode(value));
    } catch (_) {}
  }

  void setNavIndex(int index) {
    if (index < 0 || index > 4 || _selectedNavIndex == index) return;
    _selectedNavIndex = index;
    notifyListeners();
  }

  // --- Profile ---
  void updateUserProfile(UserProfileModel updated) {
    _profile = updated;
    _saveJson(_kProfileKey, updated.toJson());
    notifyListeners();
  }

  void resetDemoSession() {
    _profile = UserProfileModel.initial();
    _saveJson(_kProfileKey, _profile.toJson());
    notifyListeners();
  }

  // --- Players ---
  PlayerModel? playerById(String id) {
    for (final p in _players) {
      if (p.id == id) return p;
    }
    return null;
  }

  void toggleFavouritePlayer(String playerId) {
    final idx = _players.indexWhere((p) => p.id == playerId);
    if (idx == -1) return;
    _players[idx] =
        _players[idx].copyWith(isFavourite: !_players[idx].isFavourite);
    _saveJson(_kPlayersKey, _players.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  void updatePlayer(PlayerModel updated) {
    final idx = _players.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _players[idx] = updated;
    _saveJson(_kPlayersKey, _players.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  // --- Matches & Manual Scoreboard (Admin Operator) ---
  HockeyMatch? matchById(String id) {
    for (final m in _matches) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<HockeyMatch> matchesForTournament(String tournamentId) {
    return _matches.where((m) => m.tournamentId == tournamentId).toList();
  }

  void createMatch(HockeyMatch match) {
    _matches = [match, ..._matches];
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void updateMatchScore(String matchId, int scoreA, int scoreB) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return;
    final current = _matches[idx];
    final safeA = scoreA.clamp(0, 99);
    final safeB = scoreB.clamp(0, 99);
    _matches[idx] = current.copyWith(
      scoreA: safeA,
      scoreB: safeB,
      resultSummary: _deriveSummary(current, safeA, safeB, current.status),
    );
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void updateMatchStatus(
    String matchId,
    MatchStatus status, {
    String? periodLabel,
  }) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return;
    final current = _matches[idx];
    final period = periodLabel ??
        (status == MatchStatus.upcoming
            ? 'Scheduled'
            : status == MatchStatus.live
                ? 'Q1 • 05\''
                : 'FT');
    _matches[idx] = current.copyWith(
      status: status,
      periodLabel: period,
      resultSummary: _deriveSummary(
        current,
        current.scoreA,
        current.scoreB,
        status,
      ),
    );
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void updateMatchDetails({
    required String matchId,
    required String venue,
    required String matchDate,
    required String matchTime,
    required String periodLabel,
  }) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return;
    _matches[idx] = _matches[idx].copyWith(
      venue: venue,
      matchDate: matchDate,
      matchTime: matchTime,
      periodLabel: periodLabel,
    );
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void addMatchEvent({
    required String matchId,
    required MatchEvent event,
    bool incrementScore = false,
  }) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return;
    final current = _matches[idx];
    int nextA = current.scoreA;
    int nextB = current.scoreB;
    if (incrementScore && event.type == MatchEventType.goal) {
      if (event.teamName == current.teamA) {
        nextA += 1;
      } else if (event.teamName == current.teamB) {
        nextB += 1;
      }
    }
    final nextStatus = current.status == MatchStatus.upcoming
        ? MatchStatus.live
        : current.status;
    _matches[idx] = current.copyWith(
      scoreA: nextA,
      scoreB: nextB,
      status: nextStatus,
      periodLabel: current.status == MatchStatus.upcoming
          ? 'Q1 • ${event.minute}'
          : current.periodLabel,
      resultSummary: _deriveSummary(current, nextA, nextB, nextStatus),
      events: [event, ...current.events],
    );
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void removeMatchEvent(String matchId, String eventId) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return;
    final current = _matches[idx];
    _matches[idx] = current.copyWith(
      events: current.events.where((e) => e.id != eventId).toList(),
    );
    _saveJson(_kMatchesKey, _matches.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  String _deriveSummary(
    HockeyMatch m,
    int sA,
    int sB,
    MatchStatus status,
  ) {
    if (status == MatchStatus.upcoming) {
      return 'Scheduled • ${m.matchTime}';
    }
    if (status == MatchStatus.live) {
      if (sA == sB) return 'In progress — Level at $sA - $sB';
      final leader = sA > sB ? m.teamA : m.teamB;
      return 'In progress — $leader leading $sA - $sB';
    }
    if (sA == sB) return 'Match ended in a $sA - $sB draw';
    final winner = sA > sB ? m.teamA : m.teamB;
    final diff = (sA - sB).abs();
    return '$winner won by $diff ${diff == 1 ? 'goal' : 'goals'}';
  }

  // --- Tournaments & Admin Approval ---
  TournamentModel? tournamentById(String id) {
    for (final t in _tournaments) {
      if (t.id == id) return t;
    }
    return null;
  }

  void submitTournament(TournamentModel tournament) {
    _tournaments = [
      tournament.copyWith(
        approvalStatus: TournamentApprovalStatus.pending,
        clearRejectionReason: true,
        submittedByUser: true,
      ),
      ..._tournaments,
    ];
    _saveJson(_kTournamentsKey, _tournaments.map((t) => t.toJson()).toList());
    notifyListeners();
  }

  void approveTournament(String tournamentId) {
    final idx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (idx == -1) return;
    _tournaments[idx] = _tournaments[idx].copyWith(
      approvalStatus: TournamentApprovalStatus.approved,
      clearRejectionReason: true,
    );
    _saveJson(_kTournamentsKey, _tournaments.map((t) => t.toJson()).toList());
    notifyListeners();
  }

  void rejectTournament(String tournamentId, String reason) {
    final idx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (idx == -1) return;
    _tournaments[idx] = _tournaments[idx].copyWith(
      approvalStatus: TournamentApprovalStatus.rejected,
      rejectionReason: reason.trim(),
    );
    _saveJson(_kTournamentsKey, _tournaments.map((t) => t.toJson()).toList());
    notifyListeners();
  }

  // --- AI Coach ---
  void appendUserMessage(String prompt) {
    final nowLabel = DateFormatters.formatTime(DateTime.now());
    final msg = AICoachMessage(
      id: 'U-${DateTime.now().millisecondsSinceEpoch}',
      isUser: true,
      text: prompt,
      timestamp: nowLabel,
    );

    final curr = activeConversation;
    final nextTitle = curr.messages.isEmpty
        ? (prompt.length > 32 ? '${prompt.substring(0, 32)}...' : prompt)
        : curr.title;
    _replaceConversation(
      curr.copyWith(
        title: nextTitle,
        updatedAt: nowLabel,
        messages: [...curr.messages, msg],
      ),
    );
  }

  Future<void> askAICoach(String prompt) async {
    appendUserMessage(prompt);
    final reply = await aiCoachService.generateReply(prompt);
    final curr = activeConversation;
    _replaceConversation(
      curr.copyWith(
        updatedAt: reply.timestamp,
        messages: [...curr.messages, reply],
      ),
    );
  }

  void createNewConversation() {
    final conv = _createBlankConversation();
    _conversations = [conv, ..._conversations];
    _activeConversationId = conv.id;
    _saveJson(
      _kConversationsKey,
      _conversations.map((c) => c.toJson()).toList(),
    );
    notifyListeners();
  }

  void selectConversation(String id) {
    if (_conversations.any((c) => c.id == id)) {
      _activeConversationId = id;
      notifyListeners();
    }
  }

  void clearActiveConversation() {
    final curr = activeConversation;
    _replaceConversation(
      curr.copyWith(
        title: 'New Hockey Coaching Chat',
        updatedAt: DateFormatters.formatTime(DateTime.now()),
        messages: const [],
      ),
    );
  }

  void _replaceConversation(AIConversation updated) {
    final idx = _conversations.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      _conversations[idx] = updated;
    } else {
      _conversations = [updated, ..._conversations];
    }
    _saveJson(
      _kConversationsKey,
      _conversations.map((c) => c.toJson()).toList(),
    );
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
