import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulse_chat/features/chat/data/chat_repository.dart';
import 'package:pulse_chat/features/chat/domain/message.dart';
import 'package:pulse_chat/features/chat/presentation/chat_cubit.dart';
import 'package:pulse_chat/features/chat/presentation/room_pages.dart';

void main() {
  const url = String.fromEnvironment('PULSE_API_URL');
  const author = String.fromEnvironment('PULSE_AUTHOR', defaultValue: 'You');
  runApp(
    PulseApp(
      repository: url.isEmpty
          ? DemoChatRepository()
          : const ApiChatRepository(url),
      // The compile-time author may differ from the demo default.
      // ignore: avoid_redundant_argument_values
      author: author,
    ),
  );
}

class PulseApp extends StatelessWidget {
  const PulseApp({required this.repository, this.author = 'You', super.key});
  final ChatRepository repository;
  final String author;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PulseChat',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff6754df),
        surface: const Color(0xfff8f7ff),
      ),
      useMaterial3: true,
    ),
    home: _Inbox(repository: repository, author: author),
  );
}

class _Inbox extends StatelessWidget {
  const _Inbox({required this.repository, required this.author});
  final ChatRepository repository;
  final String author;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              const Icon(
                Icons.bubble_chart,
                color: Color(0xff6754df),
                size: 32,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'pulse.',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (!repository.live) const Chip(label: Text('Demo')),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'Messages',
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text('Stay in the loop with your people.'),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xff6754df),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.forum_outlined, color: Colors.white, size: 32),
                SizedBox(height: 16),
                Text(
                  'Good conversations start here.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Open a room to catch up or share an update.',
                  style: TextStyle(color: Color(0xffeeeaff)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Your rooms',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final room in rooms)
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xffe4dfff),
                  child: Icon(
                    room.id == 'studio'
                        ? Icons.palette_outlined
                        : room.id == 'engineering'
                        ? Icons.code
                        : Icons.coffee_outlined,
                  ),
                ),
                title: Text(
                  room.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(room.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider(
                      create: (_) {
                        final cubit = ChatCubit(repository, room.id, author);
                        unawaited(cubit.start());
                        return cubit;
                      },
                      child: _Conversation(room: room, author: author),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Conversation extends StatefulWidget {
  const _Conversation({required this.room, required this.author});
  final Room room;
  final String author;
  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final original = _controller.text;
    if (await context.read<ChatCubit>().send(original) &&
        mounted &&
        _controller.text == original) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.room.name),
      actions: [
        IconButton(
          tooltip: 'Refresh messages',
          icon: const Icon(Icons.refresh),
          onPressed: context.read<ChatCubit>().refresh,
        ),
        IconButton(
          tooltip: 'Conversation summary',
          icon: const Icon(Icons.auto_awesome),
          onPressed: () async {
            final cubit = context.read<ChatCubit>();
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => SummaryPage(
                  repository: cubit.repository,
                  room: widget.room,
                ),
              ),
            );
          },
        ),
        IconButton(
          tooltip: 'Group info',
          icon: const Icon(Icons.info_outline),
          onPressed: () async {
            final members = context
                .read<ChatCubit>()
                .state
                .messages
                .map((message) => message.author)
                .toSet();
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) =>
                    GroupInfoPage(room: widget.room, participants: members),
              ),
            );
          },
        ),
      ],
    ),
    body: SafeArea(
      child: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) => Column(
          children: [
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(state.error!),
              ),
            Expanded(
              child: state.messages.isEmpty
                  ? const Center(child: Text('Start the conversation.'))
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(20),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final message =
                            state.messages[state.messages.length - index - 1];
                        final own = message.author == widget.author;
                        return Align(
                          alignment: own
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 270),
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: own
                                  ? const Color(0xff6754df)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  message.author,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: own
                                        ? Colors.white
                                        : const Color(0xff6754df),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  message.text,
                                  style: TextStyle(
                                    color: own
                                        ? Colors.white
                                        : const Color(0xff262438),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Quick replies',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final reply in [
                    'Sounds good!',
                    'Thanks!',
                    'I’ll check.',
                  ])
                    ActionChip(
                      label: Text(reply),
                      onPressed: () => _controller.text = reply,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('message'),
                      controller: _controller,
                      maxLength: 2000,
                      decoration: const InputDecoration(
                        hintText: 'Write a message',
                        counterText: '',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: state.busy ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
