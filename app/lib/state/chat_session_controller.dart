import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../api/session_socket.dart';
import '../models/coach.dart';
import '../models/session.dart';
import '../models/ws_event.dart';
import '../settings/settings_state.dart';

typedef ChatParams = ({String kind, int sessionId});

class ChatSessionState {
  final List<SessionMessage> messages;
  final String? streamingText;
  final bool thinking;
  final bool busyTurn;
  final CoachPayload? coach;
  final bool connected;
  final bool loading;
  final String? error;
  final String? personality;
  final String? lastBatnaAlert;

  const ChatSessionState({
    this.messages = const [],
    this.streamingText,
    this.thinking = false,
    this.busyTurn = false,
    this.coach,
    this.connected = false,
    this.loading = true,
    this.error,
    this.personality,
    this.lastBatnaAlert,
  });

  ChatSessionState copyWith({
    List<SessionMessage>? messages,
    String? streamingText,
    bool clearStreamingText = false,
    bool? thinking,
    bool? busyTurn,
    CoachPayload? coach,
    bool? connected,
    bool? loading,
    String? error,
    bool clearError = false,
    String? personality,
    String? lastBatnaAlert,
  }) =>
      ChatSessionState(
        messages: messages ?? this.messages,
        streamingText: clearStreamingText ? null : (streamingText ?? this.streamingText),
        thinking: thinking ?? this.thinking,
        busyTurn: busyTurn ?? this.busyTurn,
        coach: coach ?? this.coach,
        connected: connected ?? this.connected,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
        personality: personality ?? this.personality,
        lastBatnaAlert: lastBatnaAlert ?? this.lastBatnaAlert,
      );
}

class ChatSessionController extends FamilyNotifier<ChatSessionState, ChatParams> {
  SessionSocket? _socket;
  int _tempIdCounter = -1;

  @override
  ChatSessionState build(ChatParams params) {
    ref.onDispose(() {
      _socket?.dispose();
    });
    _init(params);
    return const ChatSessionState();
  }

  Future<void> _init(ChatParams params) async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null) {
      state = state.copyWith(loading: false, error: 'Backend not configured');
      return;
    }
    try {
      final session = await api.getSession(params.sessionId);
      final visible = session.messages.where((m) => m.role != 'coach').toList();
      state = state.copyWith(
        messages: visible,
        loading: false,
        personality: session.personality,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: '$e');
    }

    final baseUrl = ref.read(settingsProvider).baseUrl;
    if (baseUrl == null) return;

    final socket = SessionSocket(baseUrl: baseUrl, kind: params.kind, sessionId: params.sessionId);
    _socket = socket;
    socket.connectedStream.listen((connected) {
      state = state.copyWith(connected: connected);
    });
    socket.events.listen(_handleEvent);
    socket.connect();
  }

  void _handleEvent(WsEvent event) {
    switch (event) {
      case WsReady(:final personality):
        state = state.copyWith(connected: true, personality: personality ?? state.personality);
      case WsThinking():
        state = state.copyWith(thinking: true);
      case WsAck():
        state = state.copyWith(busyTurn: false);
      case WsToken(:final text):
        state = state.copyWith(streamingText: (state.streamingText ?? '') + text, thinking: false);
      case WsOpponentDone(:final text):
        final msg = SessionMessage(
          id: _tempIdCounter--,
          role: 'opponent',
          content: text,
          createdAt: DateTime.now(),
        );
        state = state.copyWith(
          messages: [...state.messages, msg],
          clearStreamingText: true,
        );
      case WsCoach(:final payload):
        state = state.copyWith(
          coach: payload,
          busyTurn: false,
          thinking: false,
          lastBatnaAlert: payload.batnaAlert,
        );
      case WsError(:final detail):
        state = state.copyWith(
          error: detail,
          busyTurn: false,
          thinking: false,
          clearStreamingText: true,
        );
    }
  }

  void sendUserMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = SessionMessage(
      id: _tempIdCounter--,
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, msg],
      busyTurn: true,
      clearError: true,
    );
    _socket?.send({'type': 'user_message', 'text': trimmed});
  }

  /// Live mode only: log what the other party said (triggers a coach turn).
  void sendOpponentMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = SessionMessage(
      id: _tempIdCounter--,
      role: 'opponent',
      content: trimmed,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, msg],
      thinking: true,
      clearError: true,
    );
    _socket?.send({'type': 'opponent_message', 'text': trimmed});
  }
}

final chatSessionProvider =
    NotifierProvider.family<ChatSessionController, ChatSessionState, ChatParams>(
        ChatSessionController.new);
