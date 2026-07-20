import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/shared/models/chat_models.dart';
import 'package:jarvis_os/core/services/websocket_service.dart';

final jarvisStateProvider = StateNotifierProvider<JarvisStateNotifier, JarvisState>((ref) {
  final wsService = ref.watch(websocketServiceProvider);
  return JarvisStateNotifier(wsService);
});

class JarvisStateNotifier extends StateNotifier<JarvisState> {
  final WebSocketService _wsService;

  JarvisStateNotifier(this._wsService) : super(JarvisState()) {
    _init();
  }

  void _init() {
    _wsService.messages.listen((data) {
      _handleMessage(data);
    });

    _wsService.connect();
  }

  void _handleMessage(Map<String, dynamic> data) {
    final type = data['type'] as String?;

    switch (type) {
      case 'connected':
        state = state.copyWith(isConnected: true, status: 'online');
        break;
      case 'thinking':
        state = state.copyWith(isThinking: true, status: 'thinking');
        break;
      case 'response':
        final responseData = data['data'] as Map<String, dynamic>?;
        if (responseData != null) {
          final message = ChatMessage(
            id: responseData['message_id'] ?? '',
            role: 'assistant',
            content: responseData['response'] ?? '',
            audioUrl: responseData['audio_url'],
          );
          state = state.copyWith(
            isThinking: false,
            status: 'idle',
            messages: [...state.messages, message],
            activeConversationId: responseData['conversation_id'],
          );
        }
        break;
      case 'transcription':
        final text = data['text'] as String? ?? '';
        final userMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          role: 'user',
          content: text,
        );
        state = state.copyWith(
          isListening: false,
          messages: [...state.messages, userMessage],
        );
        break;
      case 'processing_voice':
        state = state.copyWith(isListening: false, isThinking: true);
        break;
      case 'voice_error':
        state = state.copyWith(isListening: false, status: 'error');
        break;
      case 'pong':
        break;
    }
  }

  void sendChat(String message) {
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: message,
    );
    state = state.copyWith(messages: [...state.messages, userMessage]);

    _wsService.sendChat(
      message,
      conversationId: state.activeConversationId,
    );
  }

  void startListening() {
    state = state.copyWith(isListening: true, status: 'listening');
  }

  void stopListening() {
    state = state.copyWith(isListening: false, status: 'idle');
  }

  void sendVoice(String audioBase64) {
    state = state.copyWith(isThinking: true);
    _wsService.sendVoice(audioBase64, conversationId: state.activeConversationId);
  }

  void clearMessages() {
    state = state.copyWith(messages: [], activeConversationId: null);
  }

  @override
  void dispose() {
    _wsService.dispose();
    super.dispose();
  }
}
