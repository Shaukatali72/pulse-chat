import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pulse_chat/features/chat/domain/conversation_summary.dart';
import 'package:pulse_chat/features/chat/domain/message.dart';

abstract interface class ChatRepository {
  bool get live;
  Future<List<Message>> messages(String room);
  Future<void> send(String room, Message message);
  Future<ConversationSummary> summarize(String room, {required bool useAi});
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

  @override
  Future<ConversationSummary> summarize(
    String room, {
    required bool useAi,
  }) async {
    final items = await messages(room);
    return ConversationSummary(
      mode: 'extractive',
      highlights: items.reversed
          .take(5)
          .toList()
          .reversed
          .map((item) => '${item.author}: ${item.text}')
          .toList(),
      actions: const [],
    );
  }
}

class ApiChatRepository implements ChatRepository {
  const ApiChatRepository(this.url);
  final String url;
  Map<String, String> get _headers {
    const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty && Uri.parse(url).scheme == 'https')
        'Authorization': 'Bearer $token',
    };
  }

  @override
  bool get live => true;
  Uri _endpoint(String room) => Uri.parse('$url/rooms/$room/messages');
  @override
  Future<List<Message>> messages(String room) async {
    final response = await http
        .get(_endpoint(room), headers: _headers)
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
          headers: _headers,
          body: jsonEncode({'author': message.author, 'text': message.text}),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 201) {
      throw const FormatException('Unable to send message');
    }
  }

  @override
  Future<ConversationSummary> summarize(
    String room, {
    required bool useAi,
  }) async {
    final response = await http
        .post(
          Uri.parse('$url/rooms/$room/summary'),
          headers: _headers,
          body: jsonEncode({'use_ai': useAi}),
        )
        .timeout(const Duration(seconds: 40));
    if (response.statusCode != 200) {
      throw const FormatException('Unable to summarize conversation');
    }
    return ConversationSummary.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
