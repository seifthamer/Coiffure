import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.bookingId,
    required this.senderId,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String bookingId;
  final String senderId;
  final String senderRole;
  final String senderName;
  final String text;
  final DateTime createdAt;

  /// The server's timestamp as sent, used as the polling cursor.
  String get cursor => createdAt.toUtc().toIso8601String();

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: '${json['id']}',
      bookingId: '${json['bookingId'] ?? ''}',
      senderId: '${json['senderId'] ?? ''}',
      senderRole: '${json['senderRole'] ?? ''}',
      senderName: '${json['senderName'] ?? ''}',
      text: '${json['text'] ?? ''}',
      createdAt:
          DateTime.tryParse('${json['createdAt']}') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class Conversation {
  const Conversation({
    required this.bookingId,
    required this.code,
    required this.date,
    required this.startTime,
    required this.status,
    required this.clientName,
    required this.employeeName,
    required this.locationName,
    required this.lastMessage,
    required this.unreadCount,
  });

  final String bookingId;
  final String code;
  final String date;
  final String startTime;
  final String status;
  final String clientName;
  final String employeeName;
  final String locationName;
  final ChatMessage lastMessage;
  final int unreadCount;

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final last = json['lastMessage'];
    return Conversation(
      bookingId: '${json['bookingId']}',
      code: '${json['code'] ?? ''}',
      date: '${json['date'] ?? ''}',
      startTime: '${json['startTime'] ?? ''}',
      status: '${json['status'] ?? ''}',
      clientName: '${json['clientName'] ?? ''}',
      employeeName: '${json['employeeName'] ?? ''}',
      locationName: '${json['locationName'] ?? ''}',
      lastMessage: ChatMessage.fromJson(
        last is Map ? Map<String, dynamic>.from(last) : const {},
      ),
      unreadCount: json['unreadCount'] is num
          ? (json['unreadCount'] as num).toInt()
          : 0,
    );
  }
}

class ChatRepository {
  ChatRepository(this._dio);

  final Dio _dio;

  Future<List<ChatMessage>> fetch(String bookingId, {String? after}) {
    return _send(() async {
      final response = await _dio.get<dynamic>(
        '/api/chat/bookings/$bookingId/messages',
        queryParameters: {'after': ?after},
      );
      final messages = unwrapData(response)['messages'];
      if (messages is! List) return const [];
      return messages
          .whereType<Map>()
          .map((item) => ChatMessage.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    });
  }

  Future<List<Conversation>> conversations() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/chat/conversations');
      final rows = unwrapData(response)['conversations'];
      if (rows is! List) return const [];
      return rows
          .whereType<Map>()
          .map((item) => Conversation.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    });
  }

  Future<void> markRead(String bookingId) {
    return _send(() async {
      await _dio.post<dynamic>('/api/chat/bookings/$bookingId/read');
    });
  }

  Future<ChatMessage> send(String bookingId, String text) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/chat/bookings/$bookingId/messages',
        data: {'text': text},
      );
      final message = unwrapData(response)['message'];
      if (message is! Map) throw const ApiException('INTERNAL');
      return ChatMessage.fromJson(Map<String, dynamic>.from(message));
    });
  }

  Future<T> _send<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw fromDio(error);
    }
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(dioProvider));
});
