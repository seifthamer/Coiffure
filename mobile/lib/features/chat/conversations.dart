import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_realtime.dart';
import 'chat_repository.dart';

/// The signed-in user's conversations, newest first. Reloads when a
/// message arrives or a conversation is read.
class ConversationsController extends AsyncNotifier<List<Conversation>> {
  Timer? _debounce;

  @override
  Future<List<Conversation>> build() async {
    final realtime = ref.watch(chatRealtimeProvider);
    if (realtime == null) return const [];
    final subscriptions = [
      realtime.messages.listen((_) => _reloadSoon()),
      realtime.reads.listen((_) => _reloadSoon()),
    ];
    void onConnection() {
      if (realtime.connected.value) _reloadSoon();
    }

    realtime.connected.addListener(onConnection);
    ref.onDispose(() {
      _debounce?.cancel();
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
      realtime.connected.removeListener(onConnection);
    });
    return ref.read(chatRepositoryProvider).conversations();
  }

  void _reloadSoon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), reload);
  }

  Future<void> reload() async {
    try {
      final rows = await ref.read(chatRepositoryProvider).conversations();
      state = AsyncData(rows);
    } catch (error, stack) {
      // Keep the list already on screen when a background reload fails.
      if (!state.hasValue) state = AsyncError(error, stack);
    }
  }
}

final conversationsProvider =
    AsyncNotifierProvider<ConversationsController, List<Conversation>>(
      ConversationsController.new,
    );

final unreadChatCountProvider = Provider<int>((ref) {
  final rows = ref.watch(conversationsProvider).valueOrNull ?? const [];
  return rows.fold(0, (sum, row) => sum + row.unreadCount);
});
