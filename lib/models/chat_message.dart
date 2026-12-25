enum CoachMode {
  personalCoach('Personal Coach'),
  missionGenerator('Mission Generator');

  const CoachMode(this.label);
  final String label;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.mode,
    required this.timestamp,
    this.suggestedMissionId,
  });

  final String id;
  final String text;
  final bool isUser;
  final CoachMode mode;
  final DateTime timestamp;
  final String? suggestedMissionId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'mode': mode.name,
        'timestamp': timestamp.toIso8601String(),
        'suggestedMissionId': suggestedMissionId,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String? ?? 'personalCoach';
    final mode = CoachMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => CoachMode.personalCoach,
    );
    return ChatMessage(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      isUser: json['isUser'] as bool? ?? false,
      mode: mode,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      suggestedMissionId: json['suggestedMissionId'] as String?,
    );
  }
}
