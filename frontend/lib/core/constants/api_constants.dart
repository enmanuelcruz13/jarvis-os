class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:8000';
  static const String wsUrl = 'ws://10.0.2.2:8000/ws';
  static const String apiPrefix = '/api/v1';

  static const String health = '$apiPrefix/health';
  static const String chat = '$apiPrefix/chat';
  static String conversations([String? id]) =>
      id == null ? '$apiPrefix/conversations' : '$apiPrefix/conversations/$id';
  static String messages(String conversationId) =>
      '$apiPrefix/conversations/$conversationId/messages';
  static const String reminders = '$apiPrefix/reminders';
  static const String voiceSynthesize = '$apiPrefix/voice/synthesize';
  static const String voiceTranscribe = '$apiPrefix/voice/transcribe';
  static const String users = '$apiPrefix/users';
  static const String memory = '$apiPrefix/memory';
  static const String tools = '$apiPrefix/tools';
  static const String automations = '$apiPrefix/automations';
}
