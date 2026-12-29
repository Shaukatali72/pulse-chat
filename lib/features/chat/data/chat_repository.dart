import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pulse_chat/features/chat/domain/message.dart';

abstract interface class ChatRepository {
  bool get live;
  Future<List<Message>> messages(String room);
  Future<void> send(String room, Message message);
}

class DemoChatRepository implements ChatRepository {
  @override
  bool get live => false;
  final _messages = <String, List<Message>>{
    'studio': [
      const Message('Maya', 'Morning! The new dashboard looks great.'),
      const Message('Aarav', 'Nice work! Can we review the flow today?'),
      const Message('You', 'Absolutely. I have a few ideas to share.'),
    ],
    'engineering': [
      const Message('Riya', 'The next build is ready for review.'),
    ],
    'weekend': [const Message('Sam', 'Anyone up for coffee this weekend?')],
  };
  @override
  Future<List<Message>> messages(String room) async =>
      List.unmodifiable(_messages[room] ?? []);
  @override
  Future<void> send(String room, Message message) async {
    (_messages[room] ??= []).add(message);
  }
}

class ApiChatRepository implements ChatRepository {
  const ApiChatRepository(this.url);
  final String url;
  @override
  bool get live => true;
  Uri _endpoint(String room) => Uri.parse('$url/rooms/$room/messages');
  @override
  Future<List<Message>> messages(String room) async {
    final response = await http
        .get(_endpoint(room))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw const FormatException('Unable to load chat');
    }
    final items = jsonDecode(response.body) as List<dynamic>;
    return items
        .map((item) => Message.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> send(String room, Message message) async {
    final response = await http
        .post(
          _endpoint(room),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'author': message.author, 'text': message.text}),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 201) {
      throw const FormatException('Unable to send message');
    }
  }
}
