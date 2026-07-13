import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/ws_event.dart';

/// Wraps a /ws/live/{id} or /ws/practice/{id} connection, mirroring
/// frontend/src/api/ws.ts's useSessionSocket hook. Reconnects with a short
/// backoff on unexpected drops (mobile connections drop more than a desktop
/// tab); does not reconnect after an intentional close().
class SessionSocket {
  final String baseUrl;
  final String kind; // "practice" | "live"
  final int sessionId;

  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  final _controller = StreamController<WsEvent>.broadcast();
  final _connectedController = StreamController<bool>.broadcast();
  bool _closedByUser = false;
  int _retryCount = 0;

  SessionSocket({required this.baseUrl, required this.kind, required this.sessionId});

  Stream<WsEvent> get events => _controller.stream;
  Stream<bool> get connectedStream => _connectedController.stream;

  void connect() {
    _closedByUser = false;
    _open();
  }

  void _open() {
    final uri = Uri.parse(baseUrl);
    final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
    final wsUri = Uri(
      scheme: scheme,
      host: uri.host,
      port: uri.port,
      path: '/ws/$kind/$sessionId',
    );
    try {
      _channel = WebSocketChannel.connect(wsUri);
      _sub = _channel!.stream.listen(
        (raw) {
          _retryCount = 0;
          _connectedController.add(true);
          try {
            final json = jsonDecode(raw as String) as Map<String, dynamic>;
            _controller.add(WsEvent.fromJson(json));
          } catch (e) {
            _controller.add(WsError(detail: 'Malformed message: $e'));
          }
        },
        onError: (_) => _scheduleReconnect(),
        onDone: () {
          _connectedController.add(false);
          _scheduleReconnect();
        },
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_closedByUser) return;
    _connectedController.add(false);
    _retryCount++;
    if (_retryCount > 5) return;
    final delay = Duration(milliseconds: 500 * _retryCount);
    Future.delayed(delay, () {
      if (!_closedByUser) _open();
    });
  }

  void send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null) return;
    channel.sink.add(jsonEncode(payload));
  }

  void close() {
    _closedByUser = true;
    _sub?.cancel();
    _channel?.sink.close();
  }

  void dispose() {
    close();
    _controller.close();
    _connectedController.close();
  }
}
