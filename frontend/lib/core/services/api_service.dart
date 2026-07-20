import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/core/constants/api_constants.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

class ApiService {
  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');
    http.Response response;

    final headers = {'Content-Type': 'application/json'};

    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers);
        break;
      case 'POST':
        response = await _client.post(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'PUT':
        response = await _client.put(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'DELETE':
        response = await _client.delete(uri, headers: headers);
        break;
      default:
        throw Exception('Método no soportado: $method');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error ${response.statusCode}: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> chat(String message, {String? conversationId, bool voiceResponse = false}) async {
    return _request('POST', ApiConstants.chat, body: {
      'message': message,
      'conversation_id': conversationId,
      'voice_response': voiceResponse,
    });
  }

  Future<Map<String, dynamic>> healthCheck() async {
    return _request('GET', ApiConstants.health);
  }

  Future<List<dynamic>> getConversations() async {
    final result = await _request('GET', ApiConstants.conversations());
    return result is List ? result : [];
  }

  Future<List<dynamic>> getMessages(String conversationId) async {
    final result = await _request('GET', ApiConstants.messages(conversationId));
    return result is List ? result : [];
  }

  Future<Map<String, dynamic>> createReminder(Map<String, dynamic> data) async {
    return _request('POST', ApiConstants.reminders, body: data);
  }

  Future<List<dynamic>> getReminders() async {
    final result = await _request('GET', ApiConstants.reminders);
    return result is List ? result : [];
  }

  Future<Map<String, dynamic>> synthesizeVoice(String text) async {
    return _request('POST', '${ApiConstants.voiceSynthesize}?text=${Uri.encodeComponent(text)}');
  }

  Future<List<dynamic>> getMemory() async {
    final result = await _request('GET', ApiConstants.memory);
    return result is List ? result : [];
  }

  Future<List<dynamic>> getTools() async {
    final result = await _request('GET', ApiConstants.tools);
    return result is List ? result : [];
  }
}
