class UserProfileModel {
  final String name;
  final String contact;
  final String? localAvatarPath;
  final String defaultAvatarAsset;
  final bool matchNotifications;
  final bool tournamentNotifications;
  final bool coachTipsNotifications;
  final bool isAdminDemoMode;

  const UserProfileModel({
    required this.name,
    required this.contact,
    this.localAvatarPath,
    required this.defaultAvatarAsset,
    this.matchNotifications = true,
    this.tournamentNotifications = true,
    this.coachTipsNotifications = true,
    this.isAdminDemoMode = false,
  });

  factory UserProfileModel.initial() => const UserProfileModel(
        name: 'Akshay Kumar',
        contact: 'akshay@ppghockey.local',
        defaultAvatarAsset:
            'assets/images/WhatsApp Image 2025-07-24 at 12.10.04_690a20a6.jpg',
      );

  UserProfileModel copyWith({
    String? name,
    String? contact,
    String? localAvatarPath,
    bool clearLocalAvatar = false,
    String? defaultAvatarAsset,
    bool? matchNotifications,
    bool? tournamentNotifications,
    bool? coachTipsNotifications,
    bool? isAdminDemoMode,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      contact: contact ?? this.contact,
      localAvatarPath:
          clearLocalAvatar ? null : (localAvatarPath ?? this.localAvatarPath),
      defaultAvatarAsset: defaultAvatarAsset ?? this.defaultAvatarAsset,
      matchNotifications: matchNotifications ?? this.matchNotifications,
      tournamentNotifications:
          tournamentNotifications ?? this.tournamentNotifications,
      coachTipsNotifications:
          coachTipsNotifications ?? this.coachTipsNotifications,
      isAdminDemoMode: isAdminDemoMode ?? this.isAdminDemoMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'contact': contact,
        'localAvatarPath': localAvatarPath,
        'defaultAvatarAsset': defaultAvatarAsset,
        'matchNotifications': matchNotifications,
        'tournamentNotifications': tournamentNotifications,
        'coachTipsNotifications': coachTipsNotifications,
        'isAdminDemoMode': isAdminDemoMode,
      };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        name: json['name'] as String? ?? 'Akshay Kumar',
        contact: json['contact'] as String? ?? 'akshay@ppghockey.local',
        localAvatarPath: json['localAvatarPath'] as String?,
        defaultAvatarAsset: json['defaultAvatarAsset'] as String? ??
            'assets/images/WhatsApp Image 2025-07-24 at 12.10.04_690a20a6.jpg',
        matchNotifications: json['matchNotifications'] as bool? ?? true,
        tournamentNotifications:
            json['tournamentNotifications'] as bool? ?? true,
        coachTipsNotifications:
            json['coachTipsNotifications'] as bool? ?? true,
        isAdminDemoMode: json['isAdminDemoMode'] as bool? ?? false,
      );
}
