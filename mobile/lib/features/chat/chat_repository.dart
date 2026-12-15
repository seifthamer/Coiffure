import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';

/// A voice note or document attached to a message.
class ChatAttachment {
  const ChatAttachment({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.size,
    this.durationMs,
  });

  final String id;
  final String name;
  final String mimeType;
  final int size;
  final int? durationMs;

  bool get isImage => mimeType.startsWith('image/');

  // Stored files never change, so the id identifies the content.
  @override
  bool operator ==(Object other) => other is ChatAttachment && other.id == id;

  @override
  int get hashCode => id.hashCode;

  static ChatAttachment? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = '${json['id'] ?? ''}';
    if (id.isEmpty) return null;
    return ChatAttachment(
      id: id,
      name: '${json['name'] ?? ''}',
      mimeType: '${json['mimeType'] ?? ''}',
      size: json['size'] is num ? (json['size'] as num).toInt() : 0,
      durationMs: json['durationMs'] is num
          ? (json['durationMs'] as num).toInt()
          : null,
    );
  }
}

/// `m:ss` for a voice note's length.
String formatVoiceDuration(int milliseconds) {
  final seconds = (milliseconds / 1000).round();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.bookingId,
    required this.senderId,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.createdAt,
    this.kind = 'text',
    this.attachment,
  });

  final String id;
  final String bookingId;
  final String senderId;
  final String senderRole;
  final String senderName;
  final String text;
  final DateTime createdAt;

  /// `text`, `audio` (voice note) or `file` (document).
  final String kind;
  final ChatAttachment? attachment;

  bool get isVoice => kind == 'audio' && attachment != null;
  bool get isFile => kind == 'file' && attachment != null;

  /// One-line summary in any language, e.g. for notifications.
  String get preview {
    final file = attachment;
    if (isVoice) {
      final ms = file!.durationMs;
      return ms == null ? '🎤' : '🎤 ${formatVoiceDuration(ms)}';
    }
    if (isFile) {
      return text.isEmpty ? '📎 ${file!.name}' : '📎 ${file!.name} · $text';
    }
    return text;
  }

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
      kind: '${json['kind'] ?? 'text'}',
      attachment: ChatAttachment.fromJson(json['attachment']),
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

  /// Sends a voice note (`kind: 'audio'`) or a document (`kind: 'file'`).
  /// Give either [path] (a local file) or [bytes].
  Future<ChatMessage> sendAttachment(
    String bookingId, {
    required String kind,
    required String fileName,
    String? path,
    Uint8List? bytes,
    int? durationMs,
    String? text,
  }) {
    return _send(() async {
      final file = path != null
          ? await MultipartFile.fromFile(path, filename: fileName)
          : MultipartFile.fromBytes(bytes ?? Uint8List(0), filename: fileName);
      final response = await _dio.post<dynamic>(
        '/api/chat/bookings/$bookingId/attachments',
        data: FormData.fromMap({
          'kind': kind,
          'durationMs': ?durationMs?.toString(),
          if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
          'file': file,
        }),
        options: Options(
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );
      final message = unwrapData(response)['message'];
      if (message is! Map) throw const ApiException('INTERNAL');
      return ChatMessage.fromJson(Map<String, dynamic>.from(message));
    });
  }

  /// Recently fetched attachments, kept so images and voice notes do not
  /// download again on every rebuild. Bounded to stay small.
  final _bytes = <String, Uint8List>{};
  static const _maxCachedBytes = 30 * 1024 * 1024;

  /// The attachment's content in memory. Works on every platform, web included.
  Future<Uint8List> downloadBytes(ChatAttachment attachment) {
    final cached = _bytes[attachment.id];
    if (cached != null) return Future.value(cached);
    return _send(() async {
      final response = await _dio.get<List<int>>(
        '/api/chat/files/${attachment.id}',
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 2),
        ),
      );
      final data = response.data;
      if (data == null) throw const ApiException('INTERNAL');
      final bytes = data is Uint8List ? data : Uint8List.fromList(data);
      var total = _bytes.values.fold<int>(0, (sum, b) => sum + b.length);
      while (_bytes.isNotEmpty && total + bytes.length > _maxCachedBytes) {
        total -= _bytes.remove(_bytes.keys.first)!.length;
      }
      _bytes[attachment.id] = bytes;
      return bytes;
    });
  }

  /// Downloads an attachment once to a temporary file and returns its path.
  /// Mobile and desktop only: the web has no file system.
  Future<String> download(ChatAttachment attachment) {
    return _send(() async {
      final dir = Directory(
        '${(await getTemporaryDirectory()).path}/chat_files',
      );
      await dir.create(recursive: true);
      final safeName = attachment.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final target = File('${dir.path}/${attachment.id}_$safeName');
      if (await target.exists() && await target.length() > 0) {
        return target.path;
      }
      final partial = File('${target.path}.part');
      await _dio.download(
        '/api/chat/files/${attachment.id}',
        partial.path,
        options: Options(receiveTimeout: const Duration(minutes: 2)),
      );
      await partial.rename(target.path);
      return target.path;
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
