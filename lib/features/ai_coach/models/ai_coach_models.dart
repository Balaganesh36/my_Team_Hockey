class AICoachMessage {
  final String id;
  final bool isUser;
  final String text;
  final String timestamp;
  final List<String> keyPoints;
  final String? drillTitle;
  final String? drillSummary;
  final List<String> followUps;

  const AICoachMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.keyPoints = const [],
    this.drillTitle,
    this.drillSummary,
    this.followUps = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'timestamp': timestamp,
        'keyPoints': keyPoints,
        'drillTitle': drillTitle,
        'drillSummary': drillSummary,
        'followUps': followUps,
      };

  factory AICoachMessage.fromJson(Map<String, dynamic> json) => AICoachMessage(
        id: json['id'] as String,
        isUser: json['isUser'] as bool,
        text: json['text'] as String,
        timestamp: json['timestamp'] as String,
        keyPoints: (json['keyPoints'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        drillTitle: json['drillTitle'] as String?,
        drillSummary: json['drillSummary'] as String?,
        followUps: (json['followUps'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}

class AIConversation {
  final String id;
  final String title;
  final String updatedAt;
  final List<AICoachMessage> messages;

  const AIConversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  AIConversation copyWith({
    String? id,
    String? title,
    String? updatedAt,
    List<AICoachMessage>? messages,
  }) {
    return AIConversation(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory AIConversation.fromJson(Map<String, dynamic> json) => AIConversation(
        id: json['id'] as String,
        title: json['title'] as String,
        updatedAt: json['updatedAt'] as String,
        messages: (json['messages'] as List<dynamic>? ?? [])
            .map((m) => AICoachMessage.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
