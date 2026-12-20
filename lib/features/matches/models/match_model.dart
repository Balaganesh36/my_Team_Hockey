enum MatchStatus { upcoming, live, completed }

enum MatchEventType {
  goal,
  penaltyCorner,
  greenCard,
  yellowCard,
  redCard,
}

class MatchEvent {
  final String id;
  final String minute;
  final MatchEventType type;
  final String teamName;
  final String playerName;
  final String note;

  const MatchEvent({
    required this.id,
    required this.minute,
    required this.type,
    required this.teamName,
    required this.playerName,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'minute': minute,
        'type': type.name,
        'teamName': teamName,
        'playerName': playerName,
        'note': note,
      };

  factory MatchEvent.fromJson(Map<String, dynamic> json) => MatchEvent(
        id: json['id'] as String,
        minute: json['minute'] as String,
        type: MatchEventType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => MatchEventType.goal,
        ),
        teamName: json['teamName'] as String,
        playerName: json['playerName'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

class HockeyMatch {
  final String id;
  final String tournamentId;
  final String tournamentName;
  final String teamA;
  final String teamACode;
  final String teamB;
  final String teamBCode;
  final int scoreA;
  final int scoreB;
  final MatchStatus status;
  final String periodLabel; // Q1, Q2, HT, Q3, Q4, FT, Scheduled
  final String matchDate; // YYYY-MM-DD
  final String matchTime;
  final String venue;
  final String format;
  final String resultSummary;
  final List<MatchEvent> events;

  const HockeyMatch({
    required this.id,
    required this.tournamentId,
    required this.tournamentName,
    required this.teamA,
    required this.teamACode,
    required this.teamB,
    required this.teamBCode,
    required this.scoreA,
    required this.scoreB,
    required this.status,
    required this.periodLabel,
    required this.matchDate,
    required this.matchTime,
    required this.venue,
    required this.format,
    required this.resultSummary,
    required this.events,
  });

  HockeyMatch copyWith({
    String? id,
    String? tournamentId,
    String? tournamentName,
    String? teamA,
    String? teamACode,
    String? teamB,
    String? teamBCode,
    int? scoreA,
    int? scoreB,
    MatchStatus? status,
    String? periodLabel,
    String? matchDate,
    String? matchTime,
    String? venue,
    String? format,
    String? resultSummary,
    List<MatchEvent>? events,
  }) {
    return HockeyMatch(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      tournamentName: tournamentName ?? this.tournamentName,
      teamA: teamA ?? this.teamA,
      teamACode: teamACode ?? this.teamACode,
      teamB: teamB ?? this.teamB,
      teamBCode: teamBCode ?? this.teamBCode,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      status: status ?? this.status,
      periodLabel: periodLabel ?? this.periodLabel,
      matchDate: matchDate ?? this.matchDate,
      matchTime: matchTime ?? this.matchTime,
      venue: venue ?? this.venue,
      format: format ?? this.format,
      resultSummary: resultSummary ?? this.resultSummary,
      events: events ?? this.events,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tournamentId': tournamentId,
        'tournamentName': tournamentName,
        'teamA': teamA,
        'teamACode': teamACode,
        'teamB': teamB,
        'teamBCode': teamBCode,
        'scoreA': scoreA,
        'scoreB': scoreB,
        'status': status.name,
        'periodLabel': periodLabel,
        'matchDate': matchDate,
        'matchTime': matchTime,
        'venue': venue,
        'format': format,
        'resultSummary': resultSummary,
        'events': events.map((e) => e.toJson()).toList(),
      };

  factory HockeyMatch.fromJson(Map<String, dynamic> json) => HockeyMatch(
        id: json['id'] as String,
        tournamentId: json['tournamentId'] as String? ?? '',
        tournamentName: json['tournamentName'] as String? ?? 'Club Match',
        teamA: json['teamA'] as String,
        teamACode: json['teamACode'] as String? ?? 'TMA',
        teamB: json['teamB'] as String,
        teamBCode: json['teamBCode'] as String? ?? 'TMB',
        scoreA: json['scoreA'] as int? ?? 0,
        scoreB: json['scoreB'] as int? ?? 0,
        status: MatchStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => MatchStatus.upcoming,
        ),
        periodLabel: json['periodLabel'] as String? ?? 'Scheduled',
        matchDate: json['matchDate'] as String? ?? '',
        matchTime: json['matchTime'] as String? ?? '',
        venue: json['venue'] as String? ?? '',
        format: json['format'] as String? ?? '4 × 15 min',
        resultSummary: json['resultSummary'] as String? ?? '',
        events: (json['events'] as List<dynamic>? ?? [])
            .map((e) => MatchEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
