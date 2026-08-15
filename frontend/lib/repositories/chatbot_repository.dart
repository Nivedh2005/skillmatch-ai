import '../core/network/api_client.dart';

class ChatMessage {
  final String sender; // 'user' | 'bot'
  final String message;
  ChatMessage(this.sender, this.message);
}

class ChatbotRepository {
  final _api = ApiClient.instance;

  Future<String> sendMessage(String message, {String language = 'en'}) async {
    final res = await _api.post('/chatbot/message', data: {'message': message, 'language': language});
    return res['data']['reply'] as String;
  }

  Future<List<ChatMessage>> history() async {
    final res = await _api.get('/chatbot/history');
    return (res['data']['messages'] as List)
        .map((m) => ChatMessage(m['sender'], m['message']))
        .toList();
  }
}
