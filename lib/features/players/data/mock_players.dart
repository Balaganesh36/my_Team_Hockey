import '../models/player_model.dart';

class MockPlayersRepository {
  MockPlayersRepository._();

  static const List<PlayerModel> initialPlayers = [
    PlayerModel(
      id: 'P-01',
      name: 'Akshay Kumar',
      jerseyNumber: 16,
      position: 'Defender',
      teamName: 'PPG Hockey Club',
      location: 'Coimbatore, Tamil Nadu',
      age: 22,
      height: '180 cm (5\'11")',
      playingHand: 'Right',
      experience: '6 Years • Senior Club Captain',
      biography:
          'Club captain and central defender for PPG Hockey Club. Organizes the defensive unit during penalty corners and leads turf training sessions for junior squads.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.10.04_690a20a6.jpg',
      isFavourite: true,
    ),
    PlayerModel(
      id: 'P-02',
      name: 'Bala Vijayan',
      jerseyNumber: 7,
      position: 'Midfielder',
      teamName: 'PPG Hockey Club',
      location: 'Coimbatore, Tamil Nadu',
      age: 19,
      height: '175 cm (5\'9")',
      playingHand: 'Right',
      experience: '4 Years • Inter-College & Club',
      biography:
          'Right-side midfielder known for composed possession play and quick vertical transitions between defense and the forward line.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 11.52.53_072bebbe.jpg',
      isFavourite: true,
    ),
    PlayerModel(
      id: 'P-03',
      name: 'Selvam Natarajan',
      jerseyNumber: 1,
      position: 'Goalkeeper',
      teamName: 'PPG Hockey Club',
      location: 'Salem, Tamil Nadu',
      age: 22,
      height: '183 cm (6\'0")',
      playingHand: 'Right',
      experience: '5 Years • State Division',
      biography:
          'First-choice goalkeeper specializing in penalty-corner angle positioning, vocal defensive calls, and calm shootout preparation.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.11.55_3b190d7b.jpg',
    ),
    PlayerModel(
      id: 'P-04',
      name: 'Bharathi Dhasan',
      jerseyNumber: 6,
      position: 'Forward',
      teamName: 'PPG Hockey Club',
      location: 'Coimbatore, Tamil Nadu',
      age: 19,
      height: '177 cm (5\'10")',
      playingHand: 'Right',
      experience: '4 Years • University & Club',
      biography:
          'Attacking forward operating along the baseline and top of the shooting circle, focused on crisp first-touch receptions and reverse-stick control.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 11.52.53_66396314.jpg',
    ),
    PlayerModel(
      id: 'P-05',
      name: 'Bharathi Kanan',
      jerseyNumber: 5,
      position: 'Forward',
      teamName: 'Tigers HC',
      location: 'Madurai, Tamil Nadu',
      age: 20,
      height: '173 cm (5\'8")',
      playingHand: 'Left',
      experience: '3 Years • District League',
      biography:
          'Inside-forward representing Tigers HC. Works closely with wingers on diagonal lead runs and high-press triggers.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 11.52.53_84000915.jpg',
    ),
    PlayerModel(
      id: 'P-06',
      name: 'Dhiwakar S',
      jerseyNumber: 8,
      position: 'Defender',
      teamName: 'PPG Hockey Club',
      location: 'Tiruppur, Tamil Nadu',
      age: 22,
      height: '179 cm (5\'10")',
      playingHand: 'Right',
      experience: '5 Years • Senior Club',
      biography:
          'Disciplined right fullback focused on sideline containment, clean jab tackles, and structured defensive outlets.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.13.27_4f3d50c1.jpg',
    ),
    PlayerModel(
      id: 'P-07',
      name: 'Thava Vishwa',
      jerseyNumber: 3,
      position: 'Forward',
      teamName: 'Tigers HC',
      location: 'Coimbatore, Tamil Nadu',
      age: 21,
      height: '181 cm (5\'11")',
      playingHand: 'Right',
      experience: '4 Years • Senior Club',
      biography:
          'Club captain for Tigers HC and primary penalty-corner specialist, mentoring younger attackers on set-piece routines.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.15.15_04bfdb71.jpg',
    ),
    PlayerModel(
      id: 'P-08',
      name: 'Anand M',
      jerseyNumber: 24,
      position: 'Midfielder',
      teamName: 'KCT United',
      location: 'Coimbatore, Tamil Nadu',
      age: 21,
      height: '176 cm (5\'9")',
      playingHand: 'Right',
      experience: '4 Years • Collegiate Premier',
      biography:
          'Central pivot for KCT United guiding midfield spacing, ball circulation, and defensive recovery lines.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.16.53_1db071d3.jpg',
    ),
    PlayerModel(
      id: 'P-09',
      name: 'Vigneshwaran R',
      jerseyNumber: 11,
      position: 'Defender',
      teamName: 'KCT United',
      location: 'Erode, Tamil Nadu',
      age: 22,
      height: '182 cm (6\'0")',
      playingHand: 'Right',
      experience: '5 Years • Collegiate Captain',
      biography:
          'Deep defender for KCT United concentrating on circle protection, aerial clearances, and calm communication.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.16.53_772a44e7.jpg',
    ),
    PlayerModel(
      id: 'P-10',
      name: 'Arunraj K',
      jerseyNumber: 18,
      position: 'Forward',
      teamName: 'Lions Turf',
      location: 'Erode, Tamil Nadu',
      age: 18,
      height: '171 cm (5\'7")',
      playingHand: 'Left',
      experience: '2 Years • U-21 Development',
      biography:
          'Left-wing forward developing pace on synthetic turf and tight elimination dribbles along the flank.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.23.44_b0647740.jpg',
    ),
    PlayerModel(
      id: 'P-11',
      name: 'Gowtham P',
      jerseyNumber: 46,
      position: 'Defender',
      teamName: 'Lions Turf',
      location: 'Karur, Tamil Nadu',
      age: 20,
      height: '178 cm (5\'10")',
      playingHand: 'Right',
      experience: '3 Years • District Squad',
      biography:
          'Left halfback for Lions Turf focused on compact zonal marking and quick restart passes.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.16.54_a3f57636.jpg',
    ),
    PlayerModel(
      id: 'P-12',
      name: 'Krithick S',
      jerseyNumber: 99,
      position: 'Goalkeeper',
      teamName: 'Tigers HC',
      location: 'Pollachi, Tamil Nadu',
      age: 22,
      height: '184 cm (6\'0")',
      playingHand: 'Right',
      experience: '4 Years • Club League',
      biography:
          'Experienced goalkeeper for Tigers HC dedicated to footwork drills, low dives, and organizing defensive runners.',
      imageAsset:
          'assets/images/WhatsApp Image 2025-07-24 at 12.42.14_3775dfae.jpg',
    ),
  ];
}
