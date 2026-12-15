import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../auth/auth_controller.dart';
import 'chat_repository.dart';

/// A message pushed by the server, with the booking it belongs to.
class IncomingChatMessage {
  const IncomingChatMessage({
    required this.message,
    required this.bookingCode,
    required this.clientName,
  });

  final ChatMessage message;
  final String bookingCode;
  final String clientName;

  String get bookingId => message.bookingId;
}

/// One Socket.IO connection per signed-in user. The server puts each
/// connection in a room for its user and pushes `chat:message` and
/// `chat:read` events there.
class ChatRealtime {
  ChatRealtime({
    required this.baseUrl,
    required this.storage,
    required this.dio,
  });

  final String baseUrl;
  final TokenStorage storage;
  final Dio dio;

  final _messages = StreamController<IncomingChatMessage>.broadcast();
  final _reads = StreamController<String>.broadcast();
  final connected = ValueNotifier<bool>(false);
  io.Socket? _socket;
  Timer? _retry;
  var _authFailures = 0;
  var _closed = false;

  Stream<IncomingChatMessage> get messages => _messages.stream;

  /// Booking ids whose conversation this user just marked as read.
  Stream<String> get reads => _reads.stream;

  void connect() {
    if (_closed || _socket != null) return;
    final socket = io.io(
      baseUrl,
      io.OptionBuilder()
          .setPath('/socket.io')
          .setTransports(['websocket'])
          .enableForceNew()
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(10000)
          .setAuthFn((callback) async {
            final token = await storage.readAccess();
            callback({'token': token ?? ''});
          })
          .build(),
    );
    socket.onConnect((_) {
      _authFailures = 0;
      connected.value = true;
    });
    socket.onDisconnect((_) => connected.value = false);
    socket.onConnectError(_onConnectError);
    socket.on('chat:message', _onMessage);
    socket.on('chat:read', (data) {
      if (data is Map && data['bookingId'] != null) {
        _reads.add('${data['bookingId']}');
      }
    });
    _socket = socket;
  }

  void _onMessage(dynamic data) {
    if (data is! Map) return;
    final message = data['message'];
    if (message is! Map) return;
    final booking = data['booking'] is Map
        ? Map<String, dynamic>.from(data['booking'] as Map)
        : const <String, dynamic>{};
    _messages.add(
      IncomingChatMessage(
        message: ChatMessage.fromJson(Map<String, dynamic>.from(message)),
        bookingCode: '${booking['code'] ?? ''}',
        clientName: '${booking['clientName'] ?? ''}',
      ),
    );
  }

  /// The server refused the token. The socket does not retry on its own
  /// after that, so refresh the session through the API and try again.
  Future<void> _onConnectError(dynamic error) async {
    connected.value = false;
    final code = error is Map && error['data'] is Map
        ? '${(error['data'] as Map)['code']}'
        : '';
    if (code != 'UNAUTHORIZED' || _closed) return;
    _authFailures += 1;
    if (_authFailures > 3) return;
    try {
      // A 401 here makes the auth interceptor rotate the tokens.
      await dio.get<dynamic>('/api/auth/me');
    } catch (_) {
      // The interceptor ends the session when the refresh fails.
    }
    _retry?.cancel();
    _retry = Timer(Duration(seconds: 2 * _authFailures), () {
      if (!_closed) _socket?.connect();
    });
  }

  void dispose() {
    _closed = true;
    _retry?.cancel();
    _socket?.dispose();
    _socket = null;
    connected.dispose();
    _messages.close();
    _reads.close();
  }
}

/// Null while nobody is signed in.
final chatRealtimeProvider = Provider<ChatRealtime?>((ref) {
  final userId = ref.watch(
    authControllerProvider.select(
      (auth) => auth.isAuthenticated ? auth.user?.id : null,
    ),
  );
  final baseUrl = resolveApiBaseUrl();
  if (userId == null || baseUrl == null) return null;
  final realtime = ChatRealtime(
    baseUrl: baseUrl,
    storage: ref.read(tokenStorageProvider),
    dio: ref.read(dioProvider),
  )..connect();
  ref.onDispose(realtime.dispose);
  return realtime;
});

/// The booking whose chat is on screen, so it does not raise notifications.
final activeChatProvider = StateProvider<String?>((ref) => null);
