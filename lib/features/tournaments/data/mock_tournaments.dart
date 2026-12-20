import '../../../core/constants/app_constants.dart';
import '../models/tournament_model.dart';

class MockTournamentsRepository {
  MockTournamentsRepository._();

  static List<TournamentModel> initialTournaments() {
    final now = DateTime.now();
    String iso(DateTime d) => d.toIso8601String().substring(0, 10);

    return [
      TournamentModel(
        id: 'TRN-01',
        name: 'PPG State 7s Turf Cup',
        description:
            'Premier state-level 7s synthetic turf tournament hosting senior club and collegiate hockey teams across Tamil Nadu.',
        posterAsset: AppConstants.heroImage,
        organiserName: 'PPG Sports Committee',
        contactInfo: '+91 98765 43210 • tournaments@ppghockey.local',
        venue: 'PPG Astro-Turf Arena',
        location: 'Coimbatore, Tamil Nadu',
        startDate: iso(now.subtract(const Duration(days: 1))),
        endDate: iso(now.add(const Duration(days: 3))),
        category: 'State Level',
        participatingTeamsCount: 8,
        participatingTeams: const [
          'PPG Hockey Club',
          'Tigers HC',
          'KCT United',
          'Lions Turf',
        ],
        approvalStatus: TournamentApprovalStatus.approved,
        isFeatured: true,
        submittedByUser: true,
      ),
      TournamentModel(
        id: 'TRN-02',
        name: 'District U-21 Elite Cup',
        description:
            'Regional tournament focused on U-21 development squads with full 11-a-side 4-quarter turf fixtures.',
        posterAsset: AppConstants.stadiumBannerImage,
        organiserName: 'Coimbatore District Hockey Assn.',
        contactInfo: '+91 91234 56789 • dha@hockey.local',
        venue: 'KCT Synthetic Turf',
        location: 'Coimbatore, Tamil Nadu',
        startDate: iso(now.add(const Duration(days: 2))),
        endDate: iso(now.add(const Duration(days: 6))),
        category: 'District Level',
        participatingTeamsCount: 6,
        participatingTeams: const [
          'PPG Hockey Club',
          'KCT United',
          'Tigers HC',
          'Lions Turf',
        ],
        approvalStatus: TournamentApprovalStatus.approved,
        isFeatured: true,
      ),
      TournamentModel(
        id: 'TRN-03',
        name: 'South Zone Inter-College Classic',
        description:
            'Completed regional inter-college competition featuring traditional university and club rivalries.',
        posterAsset: AppConstants.vintageStickImage,
        organiserName: 'South Zone Athletics',
        contactInfo: '+91 99887 76655 • classic@hockey.local',
        venue: 'Madurai Turf Complex',
        location: 'Madurai, Tamil Nadu',
        startDate: iso(now.subtract(const Duration(days: 10))),
        endDate: iso(now.subtract(const Duration(days: 1))),
        category: 'Inter-College',
        participatingTeamsCount: 4,
        participatingTeams: const [
          'PPG Hockey Club',
          'Lions Turf',
          'Tigers HC',
          'KCT United',
        ],
        approvalStatus: TournamentApprovalStatus.approved,
      ),
      TournamentModel(
        id: 'TRN-04',
        name: 'Erode Floodlight 7s Invitational',
        description:
            'Evening floodlight 7-a-side knockout tournament open to invited regional club teams.',
        posterAsset: AppConstants.actionTurfImage,
        organiserName: 'Lions Turf Athletics',
        contactInfo: '+91 97890 11223 • lions@hockey.local',
        venue: 'Lions Hockey Stadium',
        location: 'Erode, Tamil Nadu',
        startDate: iso(now.add(const Duration(days: 10))),
        endDate: iso(now.add(const Duration(days: 13))),
        category: 'Open 7s',
        participatingTeamsCount: 8,
        participatingTeams: const ['Lions Turf', 'PPG Hockey Club'],
        approvalStatus: TournamentApprovalStatus.pending,
        submittedByUser: true,
      ),
      TournamentModel(
        id: 'TRN-05',
        name: 'Salem Weekend Friendly Cup',
        description:
            'Two-day preseason friendly round-robin for local club squads.',
        posterAsset: AppConstants.secondaryBannerImage,
        organiserName: 'Salem Hockey Club',
        contactInfo: '+91 90001 22334 • salem@hockey.local',
        venue: 'Salem Municipal Ground',
        location: 'Salem, Tamil Nadu',
        startDate: iso(now.add(const Duration(days: 16))),
        endDate: iso(now.add(const Duration(days: 17))),
        category: 'Club Invitational',
        participatingTeamsCount: 4,
        participatingTeams: const ['PPG Hockey Club'],
        approvalStatus: TournamentApprovalStatus.rejected,
        rejectionReason:
            'Turf booking confirmation and venue safety details were incomplete.',
        submittedByUser: true,
      ),
    ];
  }
}
