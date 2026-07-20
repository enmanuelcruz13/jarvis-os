import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:jarvis_os/core/constants/api_constants.dart';

enum ConnectionStatus { disconnected, connecting, connected }

final websocketServiceProvider = Provider<WebSocketService>((ref) {
  return WebSocketService();
});

class WebSocketService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  ConnectionStatus _status = ConnectionStatus.disconnected;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _reconnectAttempts = 0;
  static const int maxReconnectAttempts = 10;

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  ConnectionStatus get status => _status;

  void connect() {
    if (_status == ConnectionStatus.connecting) return;

    _status = ConnectionStatus.connecting;
    _tryConnect();
  }

  void _tryConnect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(ApiConstants.wsUrl));

      _channel!.stream.listen(
        (data) {
          _status = ConnectionStatus.connected;
          _reconnectAttempts = 0;
          final decoded = jsonDecode(data as String);
          _messageController.add(decoded as Map<String, dynamic>);
        },
        onError: (error) {
          _status = ConnectionStatus.disconnected;
          _scheduleReconnect();
        },
        onDone: () {
          _status = ConnectionStatus.disconnected;
          _scheduleReconnect();
        },
      );

      _startPing();
    } catch (e) {
      _status = ConnectionStatus.disconnected;
      _scheduleReconnect();
    }
  }

  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      send({"type": "ping"});
    });
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= maxReconnectAttempts) return;

    _reconnectTimer?.cancel();
    final delay = Duration(seconds: (1 << _reconnectAttempts).clamp(1, 30));
    _reconnectAttempts++;

    _reconnectTimer = Timer(delay, () => _tryConnect());
  }

  void send(Map<String, dynamic> data) {
    if (_channel != null && _status == ConnectionStatus.connected) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void sendChat(String message, {String? conversationId, bool voiceResponse = false}) {
    send({
      "type": "chat",
      "message": message,
      "conversation_id": conversationId,
      "voice_response": voiceResponse,
    });
  }

  void sendVoice(String audioBase64, {String? conversationId}) {
    send({
      "type": "voice",
      "audio": audioBase64,
      "conversation_id": conversationId,
    });
  }

  void disconnect() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _status = ConnectionStatus.disconnected;
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
