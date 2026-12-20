/// Personal and team profile for a field hockey player.
/// Strictly excludes all match/career statistics or rankings.
class PlayerModel {
  final String id;
  final String name;
  final int jerseyNumber;
  final String position; // Goalkeeper, Defender, Midfielder, Forward
  final String teamName;
  final String location;
  final int age;
  final String height;
  final String playingHand; // Right, Left
  final String experience;
  final String biography;
  final String imageAsset;
  final String? localImagePath;
  final bool isFavourite;

  const PlayerModel({
    required this.id,
    required this.name,
    required this.jerseyNumber,
    required this.position,
    required this.teamName,
    required this.location,
    required this.age,
    required this.height,
    required this.playingHand,
    required this.experience,
    required this.biography,
    required this.imageAsset,
    this.localImagePath,
    this.isFavourite = false,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  PlayerModel copyWith({
    String? id,
    String? name,
    int? jerseyNumber,
    String? position,
    String? teamName,
    String? location,
    int? age,
    String? height,
    String? playingHand,
    String? experience,
    String? biography,
    String? imageAsset,
    String? localImagePath,
    bool clearLocalImage = false,
    bool? isFavourite,
  }) {
    return PlayerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      jerseyNumber: jerseyNumber ?? this.jerseyNumber,
      position: position ?? this.position,
      teamName: teamName ?? this.teamName,
      location: location ?? this.location,
      age: age ?? this.age,
      height: height ?? this.height,
      playingHand: playingHand ?? this.playingHand,
      experience: experience ?? this.experience,
      biography: biography ?? this.biography,
      imageAsset: imageAsset ?? this.imageAsset,
      localImagePath:
          clearLocalImage ? null : (localImagePath ?? this.localImagePath),
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'jerseyNumber': jerseyNumber,
        'position': position,
        'teamName': teamName,
        'location': location,
        'age': age,
        'height': height,
        'playingHand': playingHand,
        'experience': experience,
        'biography': biography,
        'imageAsset': imageAsset,
        'localImagePath': localImagePath,
        'isFavourite': isFavourite,
      };

  factory PlayerModel.fromJson(Map<String, dynamic> json) => PlayerModel(
        id: json['id'] as String,
        name: json['name'] as String,
        jerseyNumber: json['jerseyNumber'] as int? ?? 1,
        position: json['position'] as String? ?? 'Midfielder',
        teamName: json['teamName'] as String? ?? 'PPG Hockey Club',
        location: json['location'] as String? ?? 'Coimbatore, India',
        age: json['age'] as int? ?? 20,
        height: json['height'] as String? ?? "5'9\"",
        playingHand: json['playingHand'] as String? ?? 'Right',
        experience: json['experience'] as String? ?? '3 Years • Club',
        biography: json['biography'] as String? ?? '',
        imageAsset: json['imageAsset'] as String? ??
            'assets/images/WhatsApp Image 2025-07-24 at 12.10.04_690a20a6.jpg',
        localImagePath: json['localImagePath'] as String?,
        isFavourite: json['isFavourite'] as bool? ?? false,
      );
}
