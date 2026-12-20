enum TournamentApprovalStatus { pending, approved, rejected }

class TournamentModel {
  final String id;
  final String name;
  final String description;
  final String posterAsset;
  final String? localPosterPath;
  final String? matchPosterPath;
  final String organiserName;
  final String contactInfo;
  final String? registrationLink;
  final String venue;
  final String location;
  final String startDate;
  final String endDate;
  final String category;
  final int participatingTeamsCount;
  final List<String> participatingTeams;
  final TournamentApprovalStatus approvalStatus;
  final String? rejectionReason;
  final bool isFeatured;
  final bool submittedByUser;

  const TournamentModel({
    required this.id,
    required this.name,
    required this.description,
    required this.posterAsset,
    this.localPosterPath,
    this.matchPosterPath,
    required this.organiserName,
    required this.contactInfo,
    this.registrationLink,
    required this.venue,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.category,
    required this.participatingTeamsCount,
    required this.participatingTeams,
    required this.approvalStatus,
    this.rejectionReason,
    this.isFeatured = false,
    this.submittedByUser = false,
  });

  String get scheduleStatusLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    if (start != null && end != null) {
      if (today.isBefore(start)) return 'Upcoming';
      if (today.isAfter(end)) return 'Completed';
      return 'Ongoing';
    }
    return 'Upcoming';
  }

  TournamentModel copyWith({
    String? id,
    String? name,
    String? description,
    String? posterAsset,
    String? localPosterPath,
    String? matchPosterPath,
    String? organiserName,
    String? contactInfo,
    String? registrationLink,
    String? venue,
    String? location,
    String? startDate,
    String? endDate,
    String? category,
    int? participatingTeamsCount,
    List<String>? participatingTeams,
    TournamentApprovalStatus? approvalStatus,
    String? rejectionReason,
    bool clearRejectionReason = false,
    bool? isFeatured,
    bool? submittedByUser,
  }) {
    return TournamentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      posterAsset: posterAsset ?? this.posterAsset,
      localPosterPath: localPosterPath ?? this.localPosterPath,
      matchPosterPath: matchPosterPath ?? this.matchPosterPath,
      organiserName: organiserName ?? this.organiserName,
      contactInfo: contactInfo ?? this.contactInfo,
      registrationLink: registrationLink ?? this.registrationLink,
      venue: venue ?? this.venue,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      category: category ?? this.category,
      participatingTeamsCount:
          participatingTeamsCount ?? this.participatingTeamsCount,
      participatingTeams: participatingTeams ?? this.participatingTeams,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
      isFeatured: isFeatured ?? this.isFeatured,
      submittedByUser: submittedByUser ?? this.submittedByUser,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'posterAsset': posterAsset,
        'localPosterPath': localPosterPath,
        'matchPosterPath': matchPosterPath,
        'organiserName': organiserName,
        'contactInfo': contactInfo,
        'registrationLink': registrationLink,
        'venue': venue,
        'location': location,
        'startDate': startDate,
        'endDate': endDate,
        'category': category,
        'participatingTeamsCount': participatingTeamsCount,
        'participatingTeams': participatingTeams,
        'approvalStatus': approvalStatus.name,
        'rejectionReason': rejectionReason,
        'isFeatured': isFeatured,
        'submittedByUser': submittedByUser,
      };

  factory TournamentModel.fromJson(Map<String, dynamic> json) =>
      TournamentModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        posterAsset: json['posterAsset'] as String? ??
            'assets/images/9fa21978d9e1a8a4ac1e7fadf23b3027.jpg',
        localPosterPath: json['localPosterPath'] as String?,
        matchPosterPath: json['matchPosterPath'] as String?,
        organiserName: json['organiserName'] as String? ?? '',
        contactInfo: json['contactInfo'] as String? ?? '',
        registrationLink: json['registrationLink'] as String?,
        venue: json['venue'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        category: json['category'] as String? ?? 'Club Invitational',
        participatingTeamsCount: json['participatingTeamsCount'] as int? ?? 4,
        participatingTeams: (json['participatingTeams'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        approvalStatus: TournamentApprovalStatus.values.firstWhere(
          (e) => e.name == json['approvalStatus'],
          orElse: () => TournamentApprovalStatus.pending,
        ),
        rejectionReason: json['rejectionReason'] as String?,
        isFeatured: json['isFeatured'] as bool? ?? false,
        submittedByUser: json['submittedByUser'] as bool? ?? false,
      );
}
