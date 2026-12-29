import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pulse_chat/features/chat/data/chat_repository.dart';
import 'package:pulse_chat/features/chat/domain/conversation_summary.dart';
import 'package:pulse_chat/features/chat/domain/message.dart';

class GroupInfoPage extends StatelessWidget {
  const GroupInfoPage({
    required this.room,
    required this.participants,
    super.key,
  });
  final Room room;
  final Set<String> participants;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Group info')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.groups, size: 36)),
        const SizedBox(height: 16),
        Text(
          room.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(room.subtitle, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text(
          'Recent participants (${participants.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        for (final participant in participants)
          ListTile(
            leading: CircleAvatar(
              child: Text(
                participant.isEmpty ? '?' : participant[0].toUpperCase(),
              ),
            ),
            title: Text(participant),
          ),
        const Text(
          'Participants are inferred from loaded messages; authenticated membership is not implemented.',
        ),
      ],
    ),
  );
}

class SummaryPage extends StatefulWidget {
  const SummaryPage({required this.repository, required this.room, super.key});
  final ChatRepository repository;
  final Room room;
  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  ConversationSummary? _summary;
  bool _loading = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    unawaited(_load(useAi: false));
  }

  Future<void> _load({required bool useAi}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final summary = await widget.repository.summarize(
        widget.room.id,
        useAi: useAi,
      );
      if (mounted) setState(() => _summary = summary);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Could not load summary. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Conversation summary')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          color: const Color(0xffe4dfff),
          elevation: 0,
          child: ListTile(
            leading: const Icon(Icons.auto_awesome),
            title: Text(
              widget.room.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              _summary?.mode == 'live'
                  ? 'AI-generated · verify for accuracy'
                  : 'Recent message excerpts',
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null) Text(_error!),
        if (_summary case final summary?) ...[
          const SizedBox(height: 16),
          Text(
            summary.mode == 'live' ? 'Highlights' : 'Recent messages',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final highlight in summary.highlights)
            Card(
              child: ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(highlight),
              ),
            ),
          if (summary.actions.isNotEmpty) ...[
            Text('Action items', style: Theme.of(context).textTheme.titleLarge),
            for (final action in summary.actions)
              ListTile(
                leading: const Icon(Icons.task_alt),
                title: Text(action),
              ),
          ],
        ],
        if (widget.repository.live) ...[
          const SizedBox(height: 20),
          const Text(
            'Generate with AI sends recent messages to your configured AI provider. Use only with participant consent.',
          ),
          FilledButton(
            onPressed: _loading ? null : () => _load(useAi: true),
            child: const Text('Generate with AI'),
          ),
        ],
        TextButton(
          onPressed: _loading ? null : () => _load(useAi: false),
          child: const Text('Refresh excerpts'),
        ),
      ],
    ),
  );
}
