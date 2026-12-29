import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulse_chat/features/chat/data/chat_repository.dart';
import 'package:pulse_chat/features/chat/domain/message.dart';

class ChatState {
  const ChatState({this.messages = const [], this.busy = false, this.error});
  final List<Message> messages;
  final bool busy;
  final String? error;
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this.repository, this.room, this.author) : super(const ChatState());
  final ChatRepository repository;
  final String room;
  final String author;
  Timer? _timer;
  bool _loading = false;

  Future<void> start() async {
    await refresh();
    if (repository.live && !isClosed) {
      _timer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => unawaited(refresh()),
      );
    }
  }

  Future<void> refresh() async {
    if (_loading || state.busy || isClosed) return;
    _loading = true;
    try {
      final items = await repository.messages(room);
      if (!isClosed) emit(ChatState(messages: items));
    } on Exception {
      if (!isClosed) {
        emit(
          ChatState(
            messages: state.messages,
            error: 'Could not refresh. Try again.',
          ),
        );
      }
    } finally {
      _loading = false;
    }
  }

  Future<bool> send(String text) async {
    if (state.busy || _loading || text.trim().isEmpty) return false;
    emit(ChatState(messages: state.messages, busy: true));
    try {
      await repository.send(room, Message(author, text.trim()));
      if (!isClosed) {
        emit(
          ChatState(
            messages: [...state.messages, Message(author, text.trim())],
          ),
        );
        await refresh();
      }
      return true;
    } on Exception {
      if (!isClosed) {
        emit(
          ChatState(
            messages: state.messages,
            error: 'Message not sent. Retry.',
          ),
        );
      }
      return false;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
