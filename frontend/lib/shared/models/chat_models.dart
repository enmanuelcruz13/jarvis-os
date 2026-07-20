class ChatMessage {
  final String id;
  final String role;
  final String content;
  final String? audioUrl;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.audioUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      role: json['role'] ?? 'user',
      content: json['content'] ?? '',
      audioUrl: json['audio_url'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class Conversation {
  final String id;
  final String title;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.title,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Nueva conversación',
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class JarvisState {
  final String status;
  final bool isListening;
  final bool isThinking;
  final bool isConnected;
  final String currentMessage;
  final List<ChatMessage> messages;
  final String? activeConversationId;

  JarvisState({
    this.status = 'idle',
    this.isListening = false,
    this.isThinking = false,
    this.isConnected = false,
    this.currentMessage = '',
    this.messages = const [],
    this.activeConversationId,
  });

  JarvisState copyWith({
    String? status,
    bool? isListening,
    bool? isThinking,
    bool? isConnected,
    String? currentMessage,
    List<ChatMessage>? messages,
    String? activeConversationId,
  }) {
    return JarvisState(
      status: status ?? this.status,
      isListening: isListening ?? this.isListening,
      isThinking: isThinking ?? this.isThinking,
      isConnected: isConnected ?? this.isConnected,
      currentMessage: currentMessage ?? this.currentMessage,
      messages: messages ?? this.messages,
      activeConversationId: activeConversationId ?? this.activeConversationId,
    );
  }
}
