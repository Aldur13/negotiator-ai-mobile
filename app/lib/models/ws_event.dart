import 'coach.dart';

sealed class WsEvent {
  factory WsEvent.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';
    switch (type) {
      case 'ready':
        return WsReady(
          sessionId: (json['session_id'] as num?)?.toInt(),
          personality: json['personality'] as String?,
        );
      case 'thinking':
        return const WsThinking();
      case 'ack':
        return const WsAck();
      case 'token':
        return WsToken(text: json['text'] as String? ?? '');
      case 'opponent_done':
        return WsOpponentDone(text: json['text'] as String? ?? '');
      case 'coach':
        return WsCoach(payload: CoachPayload.fromJson(json));
      case 'error':
        return WsError(detail: json['detail'] as String? ?? 'Unknown error');
      default:
        return WsError(detail: 'Unknown event type: $type');
    }
  }
}

class WsReady implements WsEvent {
  final int? sessionId;
  final String? personality;
  const WsReady({this.sessionId, this.personality});
}

class WsThinking implements WsEvent {
  const WsThinking();
}

class WsAck implements WsEvent {
  const WsAck();
}

class WsToken implements WsEvent {
  final String text;
  const WsToken({required this.text});
}

class WsOpponentDone implements WsEvent {
  final String text;
  const WsOpponentDone({required this.text});
}

class WsCoach implements WsEvent {
  final CoachPayload payload;
  const WsCoach({required this.payload});
}

class WsError implements WsEvent {
  final String detail;
  const WsError({required this.detail});
}
