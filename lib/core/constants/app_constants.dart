class AppConstants {
  AppConstants._();

  static const String appName = 'Field Hockey Platform';
  static const String brandTitle = 'AI HOCKEY';
  static const String appVersion = '1.0.0';

  static const String heroImage =
      'assets/images/summer-olympic-spotlight-field-hockey-players-engage-fierce-face-off-penalty-corner-seen-up-close-359950061.webp';
  static const String vintageStickImage =
      'assets/images/close-up-vintage-field-hockey-stick-textured-ball-lush-green-grass-ai-generated-close-up-vintage-field-hockey-390696981.webp';
  static const String actionTurfImage =
      'assets/images/0d449779-543a-45dd-8917-2851183908a4.jpg';
  static const String stadiumBannerImage =
      'assets/images/9fa21978d9e1a8a4ac1e7fadf23b3027.jpg';
  static const String secondaryBannerImage = 'assets/images/download.jpeg';

  static const List<String> tournamentPosterAssets = [
    heroImage,
    stadiumBannerImage,
    vintageStickImage,
    actionTurfImage,
    secondaryBannerImage,
  ];

  static const List<String> positions = [
    'Goalkeeper',
    'Defender',
    'Midfielder',
    'Forward',
  ];

  static const List<String> tournamentCategories = [
    'State Level',
    'District Level',
    'Inter-College',
    'Club Invitational',
    'Open 7s',
  ];

  static const List<String> playingHands = [
    'Right',
    'Left',
  ];

  static const List<String> matchRulesSummary = [
    '1. Standard Match Duration: Four 15-minute quarters (or two 35-minute halves in club formats).',
    '2. Flat Stick Face: Players may only strike or control the ball with the flat side of the stick.',
    '3. Shooting Circle: Goals count only when touched by an attacker inside the opponent’s shooting circle.',
    '4. Penalty Corners: Awarded for defensive infractions inside the circle or deliberate fouls in the 23m area.',
    '5. Disciplinary Cards: Green (2-min suspension), Yellow (5+ min suspension), Red (ejection).',
  ];
}
