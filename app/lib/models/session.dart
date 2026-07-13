class SessionCreate {
  final int? scenarioId;
  final String mode; // "practice" | "live"
  final String? personality;

  SessionCreate({this.scenarioId, this.mode = 'practice', this.personality});

  Map<String, dynamic> toJson() => {
        if (scenarioId != null) 'scenario_id': scenarioId,
        'mode': mode,
        if (personality != null) 'personality': personality,
      };
}

class SessionMessage {
  final int id;
  final String role; // "user" | "opponent" | "coach"
  final String content;
  final Map<String, dynamic>? meta;
  final DateTime createdAt;

  SessionMessage({
    required this.id,
    required this.role,
    required this.content,
    this.meta,
    required this.createdAt,
  });

  factory SessionMessage.fromJson(Map<String, dynamic> json) => SessionMessage(
        id: json['id'] as int,
        role: json['role'] as String? ?? 'user',
        content: json['content'] as String? ?? '',
        meta: json['meta_json'] as Map<String, dynamic>?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}

class NegotiationSession {
  final int id;
  final int? scenarioId;
  final String mode;
  final String? personality;
  final String status; // "active" | "completed"
  final Map<String, dynamic>? memoryJson;
  final Map<String, dynamic>? styleJson;
  final DateTime createdAt;
  final DateTime? endedAt;
  final List<SessionMessage> messages;

  NegotiationSession({
    required this.id,
    this.scenarioId,
    required this.mode,
    this.personality,
    required this.status,
    this.memoryJson,
    this.styleJson,
    required this.createdAt,
    this.endedAt,
    required this.messages,
  });

  factory NegotiationSession.fromJson(Map<String, dynamic> json) => NegotiationSession(
        id: json['id'] as int,
        scenarioId: (json['scenario_id'] as num?)?.toInt(),
        mode: json['mode'] as String? ?? 'practice',
        personality: json['personality'] as String?,
        status: json['status'] as String? ?? 'active',
        memoryJson: json['memory_json'] as Map<String, dynamic>?,
        styleJson: json['style_json'] as Map<String, dynamic>?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
        endedAt: json['ended_at'] != null ? DateTime.tryParse(json['ended_at'] as String) : null,
        messages: (json['messages'] as List? ?? [])
            .map((e) => SessionMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
